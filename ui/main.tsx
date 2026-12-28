import { useState, useEffect } from "react";
import { createRoot } from "react-dom/client";
import { invoke, isTauri } from "@tauri-apps/api/core";
import { getCurrentWindow } from "@tauri-apps/api/window";
import "@fontsource-variable/inter";
import "@fontsource-variable/noto-sans-sc";
import "./design.css";
import logo from "./icon.png";
const native = isTauri();
import { Home } from "./Home";
import { Cleanup } from "./Cleanup";
import { Apps } from "./Apps";
import { Analysis } from "./Analysis";
import { History } from "./History";
import { Disk, Log, Notice, Dialog } from "./shared";
function App() {
  const [page, setPage] = useState(1),
    [disks, set] = useState<Disk[]>([]),
    [logs, record] = useState<Log[]>([]),
    [error, fail] = useState(""),
    [target, navigate] = useState(""),
    [settings, toggle] = useState(false),
    [scale, resize] = useState(1),
    [motion, reduce] = useState(localStorage.motion === "off");
  function refresh() {
    fail("");
    invoke<Disk[]>("drives")
      .then((ds) => {
        if (!ds.length) fail("未检测到可用磁盘");
        set(ds);
      })
      .catch((e) => fail(String(e)));
    invoke<Log[]>("history")
      .then(record)
      .catch((e) => fail("读取记录失败 " + e));
  }
  useEffect(() => {
    refresh();
    const fit = () => resize(Math.min(innerWidth / 1200, innerHeight / 780));
    fit();
    window.addEventListener("resize", fit);
    return () => window.removeEventListener("resize", fit);
  }, []);
  function go(n: number) {
    if (n === 7) toggle(true);
    else setPage(n);
  }
  const analyze = (path: string) => {
    navigate(path);
    go(5);
  };
  const options = disks.filter((d) => d.system === (page === 2));
  return (
    <div
      className={"view" + page + (motion ? " reduced" : "")}
      style={{ zoom: scale }}
    >
      <div className="app-window">
        <header
          data-tauri-drag-region=""
          className="h-[44px] w-full flex items-center justify-between pl-4 pr-0 shrink-0"
          style={{
            background:
              "linear-gradient(90deg, #F2F5F9 0%, #F2F5F9 212px, #FAFBFD 212px, #FAFBFD 100%)",
          }}
        >
          <div className="flex items-center gap-[10px]">
            <img src={logo} width="25" height="25" alt="" />
            <span className="text-[17px] leading-[1] font-semibold tracking-[-0.015em] text-[#172334]">
              SYSClean
            </span>
          </div>

          <div className="flex items-center h-full">
            <button
              type="button"
              className="win-btn"
              aria-label="最小化"
              onClick={() => native && getCurrentWindow().minimize()}
            >
              <svg width="10" height="10" viewBox="0 0 10 10" fill="none">
                <path
                  d="M1 5H9"
                  stroke="currentColor"
                  strokeWidth="1.1"
                  strokeLinecap="round"
                />
              </svg>
            </button>
            <button
              type="button"
              className="win-btn"
              aria-label="最大化"
              onClick={() => native && getCurrentWindow().toggleMaximize()}
            >
              <svg width="10" height="10" viewBox="0 0 10 10" fill="none">
                <rect
                  x="1.5"
                  y="1.5"
                  width="7"
                  height="7"
                  rx="1"
                  stroke="currentColor"
                  strokeWidth="1.1"
                />
              </svg>
            </button>
            <button
              type="button"
              className="win-btn win-btn-close"
              aria-label="关闭"
              onClick={() => native && getCurrentWindow().close()}
            >
              <svg width="10" height="10" viewBox="0 0 10 10" fill="none">
                <path
                  d="M1.8 1.8L8.2 8.2M8.2 1.8L1.8 8.2"
                  stroke="currentColor"
                  strokeWidth="1.15"
                  strokeLinecap="round"
                />
              </svg>
            </button>
          </div>
        </header>

        <div className="flex-1 flex min-h-0">
          <aside className="w-[212px] shrink-0 bg-[#F2F5F9] border-r border-[#E7ECF2] px-3 pt-5 pb-4 flex flex-col justify-between">
            <nav className="flex flex-col gap-[6px]" aria-label="主导航">
              <button
                className={"nav-item w-full " + (page === 1 ? "active" : "")}
                onClick={() => go(1)}
              >
                <svg
                  width="19"
                  height="19"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="1.75"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                >
                  <rect x="3.5" y="3.5" width="7" height="7" rx="1.8" />
                  <rect x="13.5" y="3.5" width="7" height="7" rx="1.8" />
                  <rect x="3.5" y="13.5" width="7" height="7" rx="1.8" />
                  <rect x="13.5" y="13.5" width="7" height="7" rx="1.8" />
                </svg>
                <span>存储概览</span>
              </button>

              <button
                className={"nav-item w-full " + (page === 2 ? "active" : "")}
                onClick={() => go(2)}
              >
                <svg
                  width="19"
                  height="19"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="1.7"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                >
                  <path d="M12 3L13.4 6.6L17 8L13.4 9.4L12 13L10.6 9.4L7 8L10.6 6.6L12 3Z" />
                  <path d="M5 14.5C5 13.67 5.67 13 6.5 13H17.5C18.33 13 19 13.67 19 14.5V18.5C19 19.6 18.1 20.5 17 20.5H7C5.9 20.5 5 19.6 5 18.5V14.5Z" />
                  <path d="M8.5 16.8H11.5" />
                </svg>
                <span>系统盘清理</span>
              </button>

              <button
                className={"nav-item w-full " + (page === 3 ? "active" : "")}
                onClick={() => go(3)}
              >
                <svg
                  width="19"
                  height="19"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="1.7"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                >
                  <rect x="3.5" y="5" width="17" height="14" rx="2.5" />
                  <path d="M3.5 14.5H20.5" />
                  <circle
                    cx="16.5"
                    cy="17"
                    r="0.8"
                    fill="currentColor"
                    stroke="none"
                  />
                </svg>
                <span>其他磁盘</span>
              </button>

              <button
                className={"nav-item w-full " + (page === 4 ? "active" : "")}
                onClick={() => go(4)}
              >
                <svg
                  width="19"
                  height="19"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="1.7"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                >
                  <rect x="4" y="4" width="6.5" height="6.5" rx="1.6" />
                  <rect x="13.5" y="4" width="6.5" height="6.5" rx="1.6" />
                  <rect x="4" y="13.5" width="6.5" height="6.5" rx="1.6" />
                  <path d="M16.75 13.75V19.75M13.75 16.75H19.75" />
                </svg>
                <span>软件管理</span>
              </button>

              <button
                className={"nav-item w-full " + (page === 5 ? "active" : "")}
                onClick={() => go(5)}
              >
                <svg
                  width="19"
                  height="19"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="1.7"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                >
                  <path d="M20.5 12A8.5 8.5 0 1 1 12 3.5" />
                  <path d="M20.5 12A8.5 8.5 0 0 0 12 3.5V12H20.5Z" />
                </svg>
                <span>空间分析</span>
              </button>

              <button
                className={"nav-item w-full " + (page === 6 ? "active" : "")}
                onClick={() => go(6)}
              >
                <svg
                  width="19"
                  height="19"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="1.7"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                >
                  <circle cx="12" cy="12" r="8.5" />
                  <path d="M12 7.8V12.2L15 14" />
                </svg>
                <span>清理记录</span>
              </button>
            </nav>

            <div className="pt-3 border-t border-[#E7ECF2] flex flex-col gap-1.5">
              <button
                className={"nav-item w-full " + (page === 7 ? "active" : "")}
                onClick={() => go(7)}
              >
                <svg
                  width="19"
                  height="19"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="1.7"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                >
                  <circle cx="12" cy="12" r="3" />
                  <path d="M19.4 15A1.65 1.65 0 0 0 19.73 16.82L19.79 16.88A2 2 0 1 1 16.96 19.71L16.9 19.65A1.65 1.65 0 0 0 15.08 19.32A1.65 1.65 0 0 0 14 20.85V21A2 2 0 1 1 10 21V20.91A1.65 1.65 0 0 0 8.92 19.4A1.65 1.65 0 0 0 7.1 19.73L7.04 19.79A2 2 0 1 1 4.21 16.96L4.27 16.9A1.65 1.65 0 0 0 4.6 15.08A1.65 1.65 0 0 0 3.07 14H3A2 2 0 1 1 3 10H3.09A1.65 1.65 0 0 0 4.6 8.92A1.65 1.65 0 0 0 4.27 7.1L4.21 7.04A2 2 0 1 1 7.04 4.21L7.1 4.27A1.65 1.65 0 0 0 8.92 4.6H9A1.65 1.65 0 0 0 10 3.09V3A2 2 0 1 1 14 3V3.09A1.65 1.65 0 0 0 15.08 4.6A1.65 1.65 0 0 0 16.9 4.27L16.96 4.21A2 2 0 1 1 19.79 7.04L19.73 7.1A1.65 1.65 0 0 0 19.4 8.92V9A1.65 1.65 0 0 0 20.91 10H21A2 2 0 1 1 21 14H20.91A1.65 1.65 0 0 0 19.4 15Z" />
                </svg>
                <span>设置</span>
              </button>
              <div className="px-3 pt-0.5 text-[12px] text-[#748297] tabular-nums">
                SYSClean v2.0.0
              </div>
            </div>
          </aside>

          {error ? (
            <Notice title={error} action={refresh} />
          ) : !disks.length ? (
            <Notice title="正在读取磁盘" loading />
          ) : page === 1 ? (
            <Home {...{ disks, refresh, go, analyze }} last={logs[0]} />
          ) : page <= 3 ? (
            options.length ? (
              <Cleanup
                key={page}
                system={page === 2}
                disks={options}
                {...{ refresh, go }}
              />
            ) : (
              <Notice title="未检测到可用磁盘" text="刷新" action={refresh} />
            )
          ) : page === 4 ? (
            <Apps />
          ) : page === 5 ? (
            <Analysis
              disks={disks}
              path={target || disks.at(-1)!.path}
              navigate={navigate}
            />
          ) : (
            <History {...{ logs, refresh }} />
          )}
        </div>
      </div>
      {settings && (
        <Dialog title="设置" close={() => toggle(false)}>
          <label className="pair">
            减少动态效果
            <input
              type="checkbox"
              checked={motion}
              onChange={(e) => {
                reduce(e.target.checked);
                localStorage.motion = e.target.checked ? "off" : "on";
              }}
            />
          </label>
          <p>SYSClean v2.0.0 · 清理记录仅保存在本机，最多保留 200 条。</p>
        </Dialog>
      )}
    </div>
  );
}
createRoot(document.getElementById("root")!).render(<App />);
