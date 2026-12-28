import { useEffect, useState, type ReactNode } from "react";
import { invoke } from "@tauri-apps/api/core";
import { Software, fmt, row, Empty, Notice, Dialog } from "./shared";
const icons: Record<string, ReactNode> = {
  "7-Zip": (
    <div className="w-[36px] h-[36px] flex items-center justify-center shrink-0">
      <svg width="34" height="34" viewBox="0 0 36 36" fill="none">
        <rect x="3" y="3" width="30" height="30" rx="7" fill="#1F2937" />
        <path
          d="M8 12H17L11.5 24H15.2L20.8 12H28V15H22.2L17.4 24H28V27H8V12Z"
          fill="#FFFFFF"
        />
        <rect x="19" y="18.5" width="9" height="3.2" rx="1" fill="#60A5FA" />
      </svg>
    </div>
  ),
  "Adobe Acrobat": (
    <div className="w-[36px] h-[36px] flex items-center justify-center shrink-0">
      <svg width="34" height="34" viewBox="0 0 36 36" fill="none">
        <rect x="3" y="3" width="30" height="30" rx="7" fill="#E1251B" />
        <path
          d="M18.2 9.2C19.6 9.2 20.1 10.7 19.3 13.4C18.5 16.1 15.8 20.8 13.1 24.4C10.9 26.9 9.2 27.1 8.5 26C7.8 24.9 9.2 22.9 12.1 21.8C15.5 20.5 20.4 19.4 23.8 19.6C26.5 19.7 27.9 20.9 27.4 22.2C26.9 23.5 24.9 23.7 22.7 22.4C19.9 20.7 17.5 16.8 17 13.1C16.7 10.7 17.2 9.2 18.2 9.2Z"
          stroke="#FFFFFF"
          strokeWidth="2.1"
          strokeLinecap="round"
          strokeLinejoin="round"
        />
      </svg>
    </div>
  ),
  Blender: (
    <div className="w-[36px] h-[36px] flex items-center justify-center shrink-0">
      <svg width="34" height="34" viewBox="0 0 36 36" fill="none">
        <circle cx="19" cy="20" r="10.5" fill="#F5792A" />
        <path
          d="M14.5 11.2L22 15.2M10.5 16.2L17.5 15.8M7.5 21.5L13.2 19.2"
          stroke="#F5792A"
          strokeWidth="3"
          strokeLinecap="round"
        />
        <circle cx="19.5" cy="20" r="5.6" fill="#FFFFFF" />
        <circle cx="19.5" cy="20" r="3.1" fill="#265787" />
      </svg>
    </div>
  ),
  Discord: (
    <div className="w-[36px] h-[36px] flex items-center justify-center shrink-0">
      <svg width="34" height="34" viewBox="0 0 36 36" fill="none">
        <rect x="3" y="4.5" width="30" height="27" rx="8" fill="#5865F2" />
        <path
          d="M24.2 12.2C22.8 11.5 21.3 11.1 19.8 10.8L19.2 12C17.7 11.8 16.3 11.8 14.8 12L14.2 10.8C12.7 11.1 11.2 11.5 9.8 12.2C7.1 16.3 6.3 20.2 6.7 24.1C8.5 25.5 10.3 26.3 12 26.8L13.1 25.1C12.3 24.8 11.5 24.4 10.8 23.9L11.4 23.4C14.8 25 19.2 25 22.6 23.4L23.2 23.9C22.5 24.4 21.7 24.8 20.9 25.1L22 26.8C23.7 26.3 25.5 25.5 27.3 24.1C27.8 19.6 26.5 15.7 24.2 12.2Z"
          fill="#FFFFFF"
        />
        <circle cx="14.1" cy="19.2" r="1.8" fill="#5865F2" />
        <circle cx="20.1" cy="19.2" r="1.8" fill="#5865F2" />
      </svg>
    </div>
  ),
  Firefox: (
    <div className="w-[36px] h-[36px] flex items-center justify-center shrink-0">
      <svg width="34" height="34" viewBox="0 0 36 36" fill="none">
        <circle cx="18" cy="18.5" r="13.5" fill="url(#ffBg)" />
        <path
          d="M25.8 9.2C27.8 11.5 29 14.7 28.8 18.2C28.4 24.2 23.5 29 17.5 29C11.8 29 7.2 24.6 7 19C6.8 14.8 9.4 11.1 13 9.7C11.8 12.4 12.6 15.3 15 16.6C14 14.3 14.7 12.2 16.8 11.2C19.2 12.8 21.2 11.5 22.2 9.4C23.5 9.1 24.7 9.1 25.8 9.2Z"
          fill="url(#ffFlame)"
        />
        <circle cx="18.2" cy="19.5" r="5.6" fill="#6D28D9" />
        <defs>
          <linearGradient
            id="ffBg"
            x1="8"
            y1="7"
            x2="28"
            y2="29"
            gradientUnits="userSpaceOnUse"
          >
            <stop stopColor="#A855F7" />
            <stop offset="1" stopColor="#4338CA" />
          </linearGradient>
          <linearGradient
            id="ffFlame"
            x1="10"
            y1="8"
            x2="27"
            y2="27"
            gradientUnits="userSpaceOnUse"
          >
            <stop stopColor="#FDE047" />
            <stop offset="0.45" stopColor="#FB923C" />
            <stop offset="1" stopColor="#EF4444" />
          </linearGradient>
        </defs>
      </svg>
    </div>
  ),
  "Google Chrome": (
    <div className="w-[36px] h-[36px] flex items-center justify-center shrink-0">
      <svg width="34" height="34" viewBox="0 0 36 36" fill="none">
        <circle cx="18" cy="18" r="13.5" fill="#F4B400" />
        <path
          d="M18 4.5C23.2 4.5 27.8 7.5 30 12H18C14.7 12 12 14.7 12 18L6.3 11.3C8.7 7.2 13 4.5 18 4.5Z"
          fill="#DB4437"
        />
        <path
          d="M6.3 11.3L12.8 22.5C14 24.5 16.4 25.3 18.6 24.7L14.2 30.9C8.9 29.4 4.8 24.5 4.5 18.7C4.4 16 5.1 13.4 6.3 11.3Z"
          fill="#0F9D58"
        />
        <circle cx="18" cy="18" r="6.2" fill="#FFFFFF" />
        <circle cx="18" cy="18" r="4.6" fill="#4285F4" />
      </svg>
    </div>
  ),
  "Microsoft Edge": (
    <div className="w-[36px] h-[36px] flex items-center justify-center shrink-0">
      <svg width="34" height="34" viewBox="0 0 36 36" fill="none">
        <path
          d="M29.8 22.8C28.4 27.5 23.8 31 18.3 31C11.5 31 6 25.6 6 18.9C6 12.1 11.6 6.5 18.6 6.5C25.3 6.5 30.6 11.4 30.9 17.8C31 19.8 29.4 21.4 27.2 21.4H17.5C17.8 24.1 20.1 25.9 23.1 25.9C25.4 25.9 27.9 24.8 29.8 22.8Z"
          fill="url(#edgeGrad)"
        />
        <path
          d="M18.6 6.5C12.3 6.5 7.1 11 6.1 17C8.2 14.3 12 13.1 15.8 14.1C18.6 14.9 20.3 17.1 20.1 19.6H27.2C29.4 19.6 31 18 30.9 16.2C30.3 10.6 25.1 6.5 18.6 6.5Z"
          fill="#38BDF8"
        />
        <defs>
          <linearGradient
            id="edgeGrad"
            x1="8"
            y1="14"
            x2="28"
            y2="30"
            gradientUnits="userSpaceOnUse"
          >
            <stop stopColor="#0284C7" />
            <stop offset="1" stopColor="#10B981" />
          </linearGradient>
        </defs>
      </svg>
    </div>
  ),
  "Microsoft Visual Studio Code": (
    <div className="w-[36px] h-[36px] flex items-center justify-center shrink-0">
      <svg width="34" height="34" viewBox="0 0 36 36" fill="none">
        <path
          d="M25.6 5.2L13.5 16.3L7.8 12L5.5 13.2L10.6 18L5.5 22.8L7.8 24L13.5 19.7L25.6 30.8L30.5 28.4V7.6L25.6 5.2Z"
          fill="#007ACC"
        />
        <path d="M25.6 5.2V30.8L30.5 28.4V7.6L25.6 5.2Z" fill="#1F9CF0" />
        <path
          d="M15.8 18L25.6 10.6V25.4L15.8 18Z"
          fill="#FFFFFF"
          fillOpacity="0.22"
        />
      </svg>
    </div>
  ),
  Notion: (
    <div className="w-[36px] h-[36px] flex items-center justify-center shrink-0">
      <svg width="34" height="34" viewBox="0 0 36 36" fill="none">
        <path
          d="M7.5 9.2L22.6 8L28.5 11.4V27.6L13.2 28.6L7.5 24.4V9.2Z"
          fill="#FFFFFF"
          stroke="#172334"
          strokeWidth="1.8"
          strokeLinejoin="round"
        />
        <path
          d="M7.5 9.2L13.2 12.8L28.5 11.4"
          stroke="#172334"
          strokeWidth="1.6"
          strokeLinejoin="round"
        />
        <path d="M13.2 12.8V28.6" stroke="#172334" strokeWidth="1.6" />
        <path
          d="M16.8 24.2V16.2L22.4 23.8V15.8"
          stroke="#172334"
          strokeWidth="1.9"
          strokeLinecap="round"
          strokeLinejoin="round"
        />
      </svg>
    </div>
  ),
  Spotify: (
    <div className="w-[36px] h-[36px] flex items-center justify-center shrink-0">
      <svg width="34" height="34" viewBox="0 0 36 36" fill="none">
        <circle cx="18" cy="18" r="13.5" fill="#1DB954" />
        <path
          d="M11.5 14.5C15.8 13.2 21.1 13.5 25 15.6"
          stroke="#FFFFFF"
          strokeWidth="2.3"
          strokeLinecap="round"
        />
        <path
          d="M12.5 18.6C16.1 17.6 20.4 17.9 23.6 19.6"
          stroke="#FFFFFF"
          strokeWidth="2"
          strokeLinecap="round"
        />
        <path
          d="M13.6 22.4C16.4 21.6 19.7 21.9 22.1 23.2"
          stroke="#FFFFFF"
          strokeWidth="1.7"
          strokeLinecap="round"
        />
      </svg>
    </div>
  ),
  "VLC media player": (
    <div className="w-[36px] h-[36px] flex items-center justify-center shrink-0">
      <svg width="34" height="34" viewBox="0 0 36 36" fill="none">
        <path
          d="M15.8 6.5C16.3 5.2 19.7 5.2 20.2 6.5L25.5 23.5H10.5L15.8 6.5Z"
          fill="#FF8800"
        />
        <path d="M14.1 12H21.9L23.2 16.2H12.8L14.1 12Z" fill="#FFFFFF" />
        <path d="M11.8 19.4H24.2L25.2 22.6H10.8L11.8 19.4Z" fill="#FFFFFF" />
        <rect x="7" y="23.5" width="22" height="5" rx="2" fill="#E67300" />
      </svg>
    </div>
  ),
};
function icon(a: Software) {
  return Object.hasOwn(icons, a.name) ? (
    icons[a.name]
  ) : (
    <div className="w-9 h-9 rounded-xl bg-[#E6EFFD] text-[#2866cc] font-semibold grid place-items-center">
      {a.name[0]}
    </div>
  );
}
function appSize(n: number) {
  return fmt(n).replace(".0 MB", " MB");
}
export function Apps() {
  const [query, search] = useState(""),
    [bySize, sort] = useState(false),
    [apps, set] = useState<Software[]>(),
    [current, choose] = useState<Software>(),
    [pending, remember] = useState(""),
    [question, confirm] = useState(false),
    [error, fail] = useState(""),
    [paths, show] = useState<string[]>();
  function reload() {
    set(undefined);
    fail("");
    invoke<Software[]>("installed")
      .then(set)
      .catch((e) => fail(String(e)));
  }
  useEffect(reload, []);
  if (error) return <Notice title={error} action={reload} />;
  if (!apps) return <Notice title="正在读取已安装软件" loading />;
  const list = apps.filter((x) =>
    (x.name + " " + x.vendor).toLowerCase().includes(query.toLowerCase()),
  );
  if (bySize) list.sort((a, b) => b.size - a.size);
  const f = current && list.includes(current) ? current : list[0];
  const ask = () => confirm(true);
  const inspect = () =>
    invoke<string[]>("leftovers", { name: pending })
      .then(show)
      .catch((e) => fail(String(e)));
  return (
    <>
      <main className="flex-1 min-w-0 bg-[#FAFBFD] px-[36px] pt-[22px] pb-[16px] flex flex-col">
        <div className="flex items-center justify-between h-[40px] shrink-0">
          <h1 className="text-[28px] leading-[36px] font-semibold tracking-[-0.02em] text-[#172334]">
            软件管理
          </h1>
          <button type="button" className="btn-quiet" onClick={reload}>
            <svg
              width="14.5"
              height="14.5"
              viewBox="0 0 24 24"
              fill="none"
              stroke="#526176"
              strokeWidth="1.9"
              strokeLinecap="round"
              strokeLinejoin="round"
            >
              <path d="M21 12A9 9 0 1 1 18.36 5.64" />
              <path d="M21 3V8.5H15.5" />
            </svg>
            <span>刷新列表</span>
          </button>
        </div>
        <div className="mt-3.5 h-[40px] flex items-center justify-between gap-3 shrink-0">
          <div className="relative w-[340px]">
            <span className="absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none">
              <svg
                width="15"
                height="15"
                viewBox="0 0 24 24"
                fill="none"
                stroke="#748297"
                strokeWidth="1.9"
                strokeLinecap="round"
                strokeLinejoin="round"
              >
                <circle cx="11" cy="11" r="7" />
                <path d="M20 20L16.65 16.65" />
              </svg>
            </span>
            <input
              value={query}
              onChange={(e) => search(e.target.value)}
              type="text"
              className="quiet-input w-full"
              placeholder="搜索软件名称或发布者"
            />
          </div>
          <div className="flex items-center gap-3.5">
            <span className="text-[13px] text-[#657489] tabular-nums">
              共 {list.length} 个软件
            </span>
            <button
              type="button"
              className="quiet-select"
              onClick={() => sort(!bySize)}
            >
              <span>{bySize ? "占用空间 ↓" : "名称 A–Z"}</span>
              <svg
                width="14"
                height="14"
                viewBox="0 0 16 16"
                fill="none"
                stroke="#657489"
                strokeWidth="1.7"
                strokeLinecap="round"
                strokeLinejoin="round"
              >
                <path d="M4 6L8 10L12 6" />
              </svg>
            </button>
          </div>
        </div>
        <section className="mt-3.5 workspace-surface flex-1 min-h-0 grid grid-cols-[65fr_35fr] overflow-hidden">
          <div className="border-r border-[#EDF1F5] flex flex-col min-h-0">
            <div className="px-5 h-[44px] flex items-center justify-between border-b border-[#EDF1F5] shrink-0">
              <span className="text-[15px] font-semibold text-[#172334]">
                已安装软件
              </span>
              <span className="text-[12.5px] text-[#748297]">
                {bySize ? "按占用空间排序" : "按名称排序"}
              </span>
            </div>
            <div className="flex-1 overflow-y-auto quiet-scroll">
              {list.map((a, k) => (
                <div
                  key={k}
                  {...row(() => choose(a))}
                  className={"app-row " + (a === f ? "is-selected" : "")}
                >
                  {icon(a)}
                  <div className="min-w-0">
                    <div className="text-[14.5px] leading-[20px] font-medium text-[#172334] truncate">
                      {a.name}
                    </div>
                    <div className="text-[12.5px] leading-[17px] text-[#657489] truncate mt-0.5">
                      {a.vendor}
                    </div>
                  </div>
                  <div className="text-right text-[13.5px] font-medium text-[#172334] tabular-nums">
                    {a.size ? appSize(a.size) : "—"}
                  </div>
                </div>
              ))}
              {!list.length && <Empty />}
            </div>
          </div>
          {f && (
            <aside className="px-[24px] py-[20px] flex flex-col min-h-0 bg-[#FFFFFF]">
              <div className="text-[12.5px] font-medium text-[#657489]">
                软件详情
              </div>
              <div className="mt-3.5 flex items-start gap-3.5">
                {icon(f)}
                <div className="min-w-0">
                  <h3 className="text-[17px] leading-[23px] font-semibold text-[#172334]">
                    {f.name}
                  </h3>
                  <div className="mt-1 text-[13px] text-[#657489]">
                    {f.vendor}
                  </div>
                </div>
              </div>
              <div className="mt-6 space-y-3.5 text-[13px]">
                <div className="flex items-center justify-between">
                  <span className="text-[#657489]">版本</span>
                  <span className="font-medium text-[#172334] tabular-nums">
                    {f.version || "—"}
                  </span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-[#657489]">占用空间</span>
                  <span className="font-medium text-[#172334] tabular-nums">
                    {f.size ? appSize(f.size) : "—"}
                  </span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-[#657489]">安装日期</span>
                  <span className="font-medium text-[#172334] tabular-nums">
                    {f.date || "—"}
                  </span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-[#657489]">安装范围</span>
                  <span className="font-medium text-[#172334]">{f.scope}</span>
                </div>
                <div className="pt-1">
                  <div className="text-[#657489] mb-1">安装位置</div>
                  <div className="text-[12.5px] leading-[18px] font-mono text-[#172334] break-all">
                    {f.path || "—"}
                  </div>
                </div>
              </div>
            </aside>
          )}
        </section>
        <footer className="h-[56px] pt-3 border-t border-[#EDF1F5] flex items-center justify-between shrink-0">
          <div className="flex items-center gap-2 text-[13.5px] text-[#526176]">
            <span className="text-[#748297]">已选择</span>
            <span className="font-medium text-[#172334]">
              {f?.name || "未选择"}
            </span>
          </div>
          <div className="flex items-center gap-2.5">
            <button
              type="button"
              className="btn-quiet"
              disabled={!pending}
              onClick={inspect}
            >
              检查卸载残留
            </button>
            <button
              disabled={!f}
              onClick={ask}
              type="button"
              className="btn-primary"
            >
              <svg
                width="15"
                height="15"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="1.9"
                strokeLinecap="round"
                strokeLinejoin="round"
              >
                <path d="M3 6H21" />
                <path d="M8 6V4.5C8 3.67 8.67 3 9.5 3H14.5C15.33 3 16 3.67 16 4.5V6" />
                <path d="M19 6L18.1 19.2C18.04 20.2 17.2 21 16.2 21H7.8C6.8 21 5.96 20.2 5.9 19.2L5 6" />
              </svg>
              <span>卸载所选软件</span>
            </button>
          </div>
        </footer>
      </main>
      {question && (
        <Dialog
          title="卸载所选软件"
          close={() => confirm(false)}
          ok="打开系统设置"
          submit={() => {
            confirm(false);
            remember(f.name);
            invoke("uninstall").catch((e) => fail(String(e)));
          }}
        >
          <p>
            请在 Windows「已安装的应用」中找到并卸载 {f.name}
            。完成后返回此处，刷新列表并检查卸载残留。
          </p>
        </Dialog>
      )}
      {paths && (
        <Dialog title={pending + " · 残留检查"} close={() => show(undefined)}>
          <p>
            仅检查本地和漫游应用数据下的同名目录。
            {paths.length
              ? "请打开目录核对，文件可能包含个人数据。"
              : "未发现同名目录。"}
          </p>
          {paths.map((path) => (
            <button
              key={path}
              className="pair break-all"
              onClick={() =>
                invoke("reveal", { path }).catch((e) => fail(String(e)))
              }
            >
              {path} ↗
            </button>
          ))}
        </Dialog>
      )}
    </>
  );
}
