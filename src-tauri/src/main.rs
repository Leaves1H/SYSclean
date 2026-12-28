#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]
use serde_json::{json, Value as V};
use std::{
    fs, io,
    os::windows::fs::{MetadataExt, OpenOptionsExt},
    path::{Path, PathBuf},
    sync::{
        atomic::{AtomicU64, Ordering},
        Mutex,
    },
    time::SystemTime,
};
use tauri::Manager;
use windows_sys::Win32::{Storage::FileSystem::*, UI::Shell::*};
mod apps;
mod cleanup;
type Result<T> = std::result::Result<T, String>;
fn wide(s: &str) -> Vec<u16> {
    s.encode_utf16().chain([0]).collect()
}
fn stamp(t: SystemTime) -> String {
    chrono::DateTime::<chrono::Local>::from(t)
        .format("%Y-%m-%d %H:%M")
        .to_string()
}
fn system() -> String {
    std::env::var("SystemDrive")
        .unwrap_or_default()
        .to_uppercase()
        + "\\"
}
#[tauri::command]
fn drives() -> Vec<V> {
    let mut v = vec![];
    for c in 'A'..='Z' {
        let path = format!("{c}:\\");
        let p = wide(&path);
        let (mut free, mut total) = (0, 0);
        if unsafe {
            GetDriveTypeW(p.as_ptr()) == 3
                && GetDiskFreeSpaceExW(p.as_ptr(), &mut free, &mut total, std::ptr::null_mut()) != 0
        } && total > 0
        {
            v.push(json!({"path":path,"system":path==system(),"free":free,"total":total}));
        }
    }
    v.sort_by_key(|x| x["system"] != true);
    v
}
fn disk(path: &str) -> Result<()> {
    if drives().iter().any(|v| v["path"] == path) {
        Ok(())
    } else {
        Err("磁盘不可用，请刷新".into())
    }
}
fn ordinary(m: &fs::Metadata) -> bool {
    m.file_attributes() & FILE_ATTRIBUTE_REPARSE_POINT == 0
}
fn validate(path: &Path) -> Result<()> {
    let s = path.to_str().ok_or("无效路径")?;
    disk(s.get(..3).ok_or("无效磁盘")?)?;
    if s.contains('/')
        || s[3..]
            .split('\\')
            .any(|x| x.ends_with(['.', ' ']) || x.contains(':'))
    {
        return Err("不支持的路径".into());
    }
    for a in path.ancestors().skip(0).filter(|x| x.parent().is_some()) {
        if !fs::symlink_metadata(a).is_ok_and(|m| ordinary(&m) && m.is_dir()) {
            return Err("目录不可访问或为链接".into());
        }
    }
    Ok(())
}
static TASK: AtomicU64 = AtomicU64::new(0);
static COUNT: AtomicU64 = AtomicU64::new(0);
#[tauri::command]
fn progress() -> u64 {
    COUNT.load(Ordering::Relaxed)
}
#[tauri::command]
fn cancel() {
    TASK.fetch_add(1, Ordering::SeqCst);
}
struct Tree {
    task: u64,
    large: Vec<(u64, PathBuf, SystemTime)>,
    skipped: usize,
    items: Vec<V>,
}
fn node(p: &Path, size: u64, dir: bool, time: SystemTime) -> V {
    json!({"name":p.file_name().unwrap_or_default().to_string_lossy(),"path":p.to_string_lossy(),"dir":dir,"size":size,"time":stamp(time)})
}
impl Tree {
    fn walk(&mut self, path: &Path, depth: usize) -> Result<u64> {
        let mut sum = 0u64;
        if depth > 128 {
            self.skipped += 1;
            return Ok(0);
        }
        let Ok(entries) = fs::read_dir(path) else {
            if depth == 0 {
                return Err("无法读取此目录".into());
            }
            self.skipped += 1;
            return Ok(0);
        };
        for entry in entries {
            if self.task != TASK.load(Ordering::Relaxed) {
                return Err("分析已取消".into());
            }
            COUNT.fetch_add(1, Ordering::Relaxed);
            let Ok(e) = entry else {
                self.skipped += 1;
                continue;
            };
            let Ok(m) = e.metadata() else {
                self.skipped += 1;
                continue;
            };
            if !ordinary(&m) {
                self.skipped += 1;
                continue;
            }
            let p = e.path();
            let time = m.modified().unwrap_or(SystemTime::UNIX_EPOCH);
            let size = if m.is_dir() {
                self.walk(&p, depth + 1)?
            } else {
                if self.large.len() < 30 || m.len() > self.large[29].0 {
                    self.large.push((m.len(), p.clone(), time));
                    self.large.sort_by_key(|x| std::cmp::Reverse(x.0));
                    self.large.truncate(30);
                }
                m.len()
            };
            sum = sum.saturating_add(size);
            if depth == 0 {
                self.items.push(node(&p, size, m.is_dir(), time))
            }
        }
        Ok(sum)
    }
}
#[tauri::command]
async fn analyze(path: String) -> Result<V> {
    let task = TASK.fetch_add(1, Ordering::SeqCst) + 1;
    tauri::async_runtime::spawn_blocking(move || {
        COUNT.store(0, Ordering::Relaxed);
        let p = Path::new(&path);
        validate(p)?;
        let mut tree = Tree {
            task,
            large: vec![],
            skipped: 0,
            items: vec![],
        };
        let size = tree.walk(p, 0)?;
        tree.items
            .sort_by_key(|v| std::cmp::Reverse(v["size"].as_u64()));
        let large: Vec<_> = tree
            .large
            .into_iter()
            .map(|(s, p, t)| node(&p, s, false, t))
            .collect();
        Ok(json!({"items":tree.items,"large":large,"size":size,"skipped":tree.skipped}))
    })
    .await
    .map_err(|e| e.to_string())?
}
#[tauri::command]
fn reveal(path: String) -> Result<()> {
    validate(Path::new(&path))?;
    let explorer = PathBuf::from(std::env::var_os("SystemRoot").ok_or("Windows 目录不可用")?)
        .join("explorer.exe");
    std::process::Command::new(explorer)
        .arg(path)
        .spawn()
        .map_err(|e| e.to_string())?;
    Ok(())
}
fn main() {
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![
            drives,
            analyze,
            progress,
            cancel,
            reveal,
            cleanup::scan,
            cleanup::clean,
            cleanup::history,
            apps::installed,
            apps::uninstall,
            apps::leftovers
        ])
        .run(tauri::generate_context!())
        .expect("启动 SYSClean 失败");
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn invalid_disk() {
        for bad in ["", r"\\network\share", "C:", "..", "C:\\temp"] {
            assert!(disk(bad).is_err())
        }
    }
    #[test]
    fn tree_totals() {
        let dir = std::env::temp_dir().join(format!("sysclean-test-{}", std::process::id()));
        fs::create_dir(&dir).unwrap();
        for n in 1..=40 {
            fs::write(dir.join(n.to_string()), vec![0u8; n]).unwrap()
        }
        let mut t = Tree {
            task: 0,
            large: vec![],
            items: vec![],
            skipped: 0,
        };
        assert_eq!(t.walk(&dir, 0).unwrap(), 820);
        assert_eq!(t.large.len(), 30);
        assert_eq!(t.large[0].0, 40);
        fs::remove_dir_all(dir).unwrap()
    }
}
