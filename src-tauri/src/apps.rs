use super::*;
use windows::{
    Management::Deployment::PackageManager,
    Win32::System::WinRT::{RoInitialize, RoUninitialize, RO_INIT_MULTITHREADED},
};
use winreg::{enums::*, RegKey};
fn inventory() -> Vec<V> {
    let mut rows = vec![];
    for (hive, scope, flag) in [
        (HKEY_LOCAL_MACHINE, "所有用户", KEY_WOW64_64KEY),
        (HKEY_LOCAL_MACHINE, "所有用户", KEY_WOW64_32KEY),
        (HKEY_CURRENT_USER, "当前用户", 0),
    ] {
        let Ok(key) = RegKey::predef(hive).open_subkey_with_flags(
            r"Software\Microsoft\Windows\CurrentVersion\Uninstall",
            KEY_READ | flag,
        ) else {
            continue;
        };
        for k in key.enum_keys().flatten() {
            let Ok(app) = key.open_subkey(&k) else {
                continue;
            };
            let field = |s: &str| app.get_value::<String, _>(s).unwrap_or_default();
            let name = field("DisplayName");
            if name.trim().is_empty()
                || app.get_value::<u32, _>("SystemComponent").ok() == Some(1)
                || !field("ParentKeyName").is_empty()
            {
                continue;
            }
            let size =
                u64::from(app.get_value::<u32, _>("EstimatedSize").unwrap_or_default()) * 1024;
            rows.push(json!({"name":name,"vendor":field("Publisher"),"version":field("DisplayVersion"),"size":size,"path":field("InstallLocation"),"date":field("InstallDate"),"scope":scope}));
        }
    }
    if unsafe { RoInitialize(RO_INIT_MULTITHREADED) }.is_ok() {
        if let Ok(pkgs) =
            PackageManager::new().and_then(|m| m.FindPackagesByUserSecurityId(&Default::default()))
        {
            for p in pkgs {
                if p.IsFramework().unwrap_or(true) || p.IsResourcePackage().unwrap_or(true) {
                    continue;
                }
                let Ok(name) = p.DisplayName() else { continue };
                if name.is_empty() {
                    continue;
                }
                let path = p
                    .InstalledLocation()
                    .and_then(|l| l.Path())
                    .unwrap_or_default();
                let version = p
                    .Id()
                    .and_then(|i| i.Version())
                    .map(|v| format!("{}.{}.{}.{}", v.Major, v.Minor, v.Build, v.Revision))
                    .unwrap_or_default();
                rows.push(json!({"name":name.to_string(),"vendor":p.PublisherDisplayName().unwrap_or_default().to_string(),"version":version,"size":0,"date":"","scope":"Microsoft Store","path":path.to_string()}));
            }
        }
        unsafe { RoUninitialize() }
    }
    rows.sort_by_cached_key(|v| v["name"].as_str().unwrap_or_default().to_lowercase());
    rows.dedup();
    rows
}
#[tauri::command]
pub async fn installed() -> Result<Vec<V>> {
    tauri::async_runtime::spawn_blocking(inventory)
        .await
        .map_err(|e| e.to_string())
}
// Never execute arbitrary command lines from per-user uninstall keys.
#[tauri::command]
pub fn uninstall() -> Result<()> {
    let r = unsafe {
        ShellExecuteW(
            std::ptr::null_mut(),
            wide("open").as_ptr(),
            wide("ms-settings:appsfeatures").as_ptr(),
            std::ptr::null(),
            std::ptr::null(),
            1,
        )
    };
    if (r as usize) <= 32 {
        Err("无法打开 Windows 已安装的应用".into())
    } else {
        Ok(())
    }
}
#[tauri::command]
pub async fn leftovers(name: String) -> Result<Vec<String>> {
    if name.len() < 3 || name.contains(['\\', '/', ':']) || name.ends_with(['.', ' ']) {
        return Err("无法安全匹配目录".into());
    }
    if installed().await?.iter().any(|v| {
        v["name"]
            .as_str()
            .is_some_and(|s| s.eq_ignore_ascii_case(&name))
    }) {
        return Err("软件仍在安装列表中，请完成卸载再检查".into());
    }
    Ok(["LOCALAPPDATA", "APPDATA"]
        .into_iter()
        .filter_map(std::env::var_os)
        .map(|d| PathBuf::from(d).join(&name))
        .filter(|p| validate(p).is_ok())
        .map(|p| p.to_string_lossy().into_owned())
        .collect())
}
