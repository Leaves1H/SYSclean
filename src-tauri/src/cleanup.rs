use super::*;
use std::os::windows::io::AsRawHandle;
struct Candidate {
    path: PathBuf,
    size: u64,
    time: SystemTime,
}
struct Group {
    view: V,
    files: Vec<Candidate>,
    bin: Option<(u64, u64)>,
}
struct Plan {
    id: u64,
    path: String,
    groups: Vec<Group>,
}
static PLAN: Mutex<Option<Plan>> = Mutex::new(None);
static SERIAL: AtomicU64 = AtomicU64::new(0);
fn bin(path: &str) -> Option<(u64, u64)> {
    let mut q = SHQUERYRBINFO {
        cbSize: std::mem::size_of::<SHQUERYRBINFO>() as u32,
        i64Size: 0,
        i64NumItems: 0,
    };
    (unsafe { SHQueryRecycleBinW(wide(path).as_ptr(), &mut q) } == 0
        && q.i64Size >= 0
        && q.i64NumItems >= 0)
        .then_some((q.i64Size as u64, q.i64NumItems as u64))
}
fn locked(name: &str, path: &Path, rule: &str) -> Group {
    Group {
        view: json!({"name":name,"path":path.to_string_lossy(),"rule":rule,"level":2,"size":0,"count":0,"samples":[]}),
        files: vec![],
        bin: None,
    }
}
fn collect(root: &Path, days: u64, thumb: bool) -> io::Result<Vec<Candidate>> {
    let mut stack = vec![root.to_owned()];
    let mut files = vec![];
    while let Some(p) = stack.pop() {
        for entry in fs::read_dir(p)? {
            let entry = entry?;
            let m = entry.metadata()?;
            if !ordinary(&m) {
                continue;
            }
            if m.is_dir() {
                if !thumb {
                    stack.push(entry.path())
                }
                continue;
            }
            let name = entry.file_name().to_string_lossy().to_lowercase();
            if thumb && !(name.starts_with("thumbcache_") && name.ends_with(".db")) {
                continue;
            }
            let time = m.modified()?;
            if m.is_file() && time.elapsed().is_ok_and(|age| age.as_secs() > days * 86400) {
                files.push(Candidate {
                    path: entry.path(),
                    size: m.len(),
                    time,
                })
            }
        }
    }
    Ok(files)
}
fn folder(
    groups: &mut Vec<Group>,
    disk_path: &str,
    name: &str,
    root: PathBuf,
    days: u64,
    level: u8,
    thumb: bool,
) {
    if !root.starts_with(disk_path) || matches!(root.try_exists(), Ok(false)) {
        return;
    }
    let Some(files) = validate(&root)
        .ok()
        .and_then(|_| collect(&root, days, thumb).ok())
    else {
        groups.push(locked(
            name,
            &root,
            "当前权限无法完整读取，或路径包含链接。",
        ));
        return;
    };
    if files.is_empty() {
        return;
    }
    let size: u64 = files.iter().map(|f| f.size).sum();
    let samples: Vec<_> = files
        .iter()
        .take(30)
        .map(|f| node(&f.path, f.size, false, f.time))
        .collect();
    let pattern = if thumb { "thumbcache_*.db" } else { "文件" };
    groups.push(Group{view:json!({"name":name,"path":root.to_string_lossy(),"level":level,"size":size,"count":files.len(),"samples":samples,"rule":format!("仅处理上次修改时间超过 {days} 天的{pattern}。")}),files,bin:None});
}
#[tauri::command]
pub async fn scan(path: String) -> Result<V> {
    let id = SERIAL.fetch_add(1, Ordering::SeqCst) + 1;
    tauri::async_runtime::spawn_blocking(move || {
        disk(&path)?;
        let root = Path::new(&path);
        let mut groups = vec![];
        let sys = system();
        disk(&sys)?;
        let windows = PathBuf::from(std::env::var_os("SystemRoot").ok_or("系统目录不可用")?);
        if path == sys {
            let local = PathBuf::from(std::env::var_os("LOCALAPPDATA").ok_or("用户目录不可用")?);
            for (name, p, d, t) in [
                ("当前用户临时文件", local.join("Temp"), 2, false),
                ("Windows 临时文件", windows.join("Temp"), 2, false),
                (
                    "缩略图缓存",
                    local.join(r"Microsoft\Windows\Explorer"),
                    7,
                    true,
                ),
                (
                    "Edge 浏览器缓存",
                    local.join(r"Microsoft\Edge\User Data\Default\Cache"),
                    2,
                    false,
                ),
                (
                    "Chrome 浏览器缓存",
                    local.join(r"Google\Chrome\User Data\Default\Cache"),
                    2,
                    false,
                ),
            ] {
                folder(&mut groups, &path, name, p, d, 0, t)
            }
        }
        let mut recycle = locked(
            "回收站",
            &root.join("$RECYCLE.BIN"),
            "无法读取此磁盘回收站。",
        );
        if let Some((size, count)) = bin(&path) {
            if count != 0 {
                recycle.view["size"] = json!(size);
                recycle.view["count"] = json!(count);
                recycle.view["level"] = json!(1);
                recycle.view["rule"] = json!("清空当前磁盘回收站。");
                recycle.bin = Some((size, count));
                groups.push(recycle)
            }
        } else {
            groups.push(recycle)
        }
        if path == sys {
            folder(
                &mut groups,
                &path,
                "Windows 更新下载缓存",
                windows.join(r"SoftwareDistribution\Download"),
                7,
                1,
                false,
            )
        } else {
            for dir in ["Temp", "Tmp"] {
                folder(
                    &mut groups,
                    &path,
                    &format!("磁盘临时目录 {dir}"),
                    root.join(dir),
                    7,
                    1,
                    false,
                )
            }
        }
        groups.push(locked(
            "系统卷信息",
            &root.join("System Volume Information"),
            "Windows 保护的还原与索引数据。",
        ));
        if path == sys {
            groups.push(locked(
                "Windows 组件存储",
                &windows.join("WinSxS"),
                "由 Windows 维护，禁止手动清理。",
            ))
        }
        let result = json!({"id":id,"items":groups.iter().map(|g|&g.view).collect::<Vec<_>>()});
        let mut plan = PLAN.lock().map_err(|_| "扫描状态不可用")?;
        if id != SERIAL.load(Ordering::SeqCst) {
            return Err("扫描已替换".into());
        }
        *plan = Some(Plan { id, path, groups });
        Ok(result)
    })
    .await
    .map_err(|e| e.to_string())?
}
// Pin each ancestor without delete sharing, then check and delete through the same file handle.
fn remove(f: &Candidate) -> io::Result<()> {
    let mut guards = vec![];
    for p in f
        .path
        .ancestors()
        .skip(1)
        .filter(|a| a.parent().is_some())
        .collect::<Vec<_>>()
        .into_iter()
        .rev()
    {
        let h = fs::OpenOptions::new()
            .access_mode(FILE_READ_ATTRIBUTES)
            .share_mode(FILE_SHARE_READ | FILE_SHARE_WRITE)
            .custom_flags(FILE_FLAG_BACKUP_SEMANTICS | FILE_FLAG_OPEN_REPARSE_POINT)
            .open(p)?;
        let m = h.metadata()?;
        if !ordinary(&m) || !m.is_dir() {
            return Err(io::ErrorKind::InvalidInput.into());
        }
        guards.push(h);
    }
    let h = fs::OpenOptions::new()
        .access_mode(DELETE | FILE_READ_ATTRIBUTES)
        .share_mode(FILE_SHARE_READ)
        .custom_flags(FILE_FLAG_OPEN_REPARSE_POINT)
        .open(&f.path)?;
    let m = h.metadata()?;
    if !ordinary(&m) || !m.is_file() || m.len() != f.size || m.modified()? != f.time {
        return Err(io::ErrorKind::InvalidInput.into());
    }
    let info = FILE_DISPOSITION_INFO { DeleteFile: true };
    if unsafe {
        SetFileInformationByHandle(
            h.as_raw_handle(),
            FileDispositionInfo,
            (&info as *const FILE_DISPOSITION_INFO).cast(),
            std::mem::size_of_val(&info) as u32,
        )
    } == 0
    {
        return Err(io::Error::last_os_error());
    }
    Ok(())
}
fn log(app: &tauri::AppHandle) -> Result<PathBuf> {
    let d = app.path().app_local_data_dir().map_err(|e| e.to_string())?;
    fs::create_dir_all(&d).map_err(|e| e.to_string())?;
    Ok(d.join("history.json"))
}
#[tauri::command]
pub fn history(app: tauri::AppHandle) -> Result<Vec<V>> {
    match fs::read(log(&app)?) {
        Ok(b) => serde_json::from_slice(&b).map_err(|e| e.to_string()),
        Err(e) if e.kind() == io::ErrorKind::NotFound => Ok(vec![]),
        Err(e) => Err(e.to_string()),
    }
}
static BUSY: Mutex<()> = Mutex::new(());
#[tauri::command]
pub async fn clean(app: tauri::AppHandle, id: u64, mut selected: Vec<usize>) -> Result<V> {
    tauri::async_runtime::spawn_blocking(move||{
 let _busy=BUSY.try_lock().map_err(|_|"正在清理")?;
 let plan=PLAN.lock().map_err(|_|"扫描不可用")?.take().filter(|p|p.id==id).ok_or("请重新扫描")?;
 disk(&plan.path)?;
 selected.sort_unstable();selected.dedup();
 if selected.is_empty()||selected.iter().any(|i|plan.groups.get(*i).is_none_or(|g|g.view["level"]==2)){return Err("无效选择".into())}
 let mut logs=history(app.clone())?;let path=log(&app)?;
 let mut total=0;let mut skipped=0;let mut details=vec![];
 for i in selected{
 let g=&plan.groups[i];let mut size=0;let before=skipped;
 if let Some(snapshot)=g.bin{
 if Some(snapshot)==bin(&plan.path)&&unsafe{SHEmptyRecycleBinW(std::ptr::null_mut(),wide(&plan.path).as_ptr(),SHERB_NOCONFIRMATION|SHERB_NOPROGRESSUI|SHERB_NOSOUND)}==0{size=snapshot.0}else{skipped+=1}
 }else{for f in &g.files{if remove(f).is_ok(){size+=f.size}else{skipped+=1}}}
 total+=size;details.push(json!({"name":g.view["name"],"size":size,"skipped":skipped-before}));
 }
 let mut result=json!({"time":stamp(SystemTime::now()),"path":plan.path,"name":if plan.path==system(){"系统盘清理"}else{"其他磁盘清理"},"size":total,"skipped":skipped,"details":details});
 logs.insert(0,result.clone());logs.truncate(200);
 let tmp=path.with_extension("tmp");
 if fs::write(&tmp,json!(logs).to_string()).and_then(|_|fs::rename(tmp,path)).is_err(){result["warning"]=json!("记录保存失败")}
 Ok(result)
 }).await.map_err(|e|e.to_string())?
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn changed_file_is_preserved() {
        let path = std::env::temp_dir().join(format!("sysclean-guard-{}", std::process::id()));
        fs::write(&path, b"original").unwrap();
        let time = path.metadata().unwrap().modified().unwrap();
        fs::write(&path, b"changed").unwrap();
        assert!(remove(&Candidate {
            path: path.clone(),
            size: 8,
            time
        })
        .is_err());
        assert_eq!(fs::read(&path).unwrap(), b"changed");
        let time = path.metadata().unwrap().modified().unwrap();
        remove(&Candidate {
            path: path.clone(),
            size: 7,
            time,
        })
        .unwrap();
        assert!(!path.exists());
    }
}
