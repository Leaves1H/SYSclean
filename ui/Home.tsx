import { useState } from "react";

import {
  Disk,
  Log,
  Action,
  Go,
  compact,
  short,
  fmt,
  tight,
  percent,
  label,
  Ticks,
} from "./shared";
export function Home({
  disks,
  last,
  refresh,
  go,
  analyze,
}: {
  disks: Disk[];
  last?: Log;
  refresh: Action;
  go: Go;
  analyze: (path: string) => void;
}) {
  const [hover, setHover] = useState<Disk>();
  const free = disks.reduce((a, d) => a + d.free, 0),
    total = disks.reduce((a, d) => a + d.total, 0),
    sys = disks.find((d) => d.system);
  const ratio = percent(hover ?? { total, free, path: "", system: false });
  return (
    <main className="flex-1 bg-[#FAFBFD] px-9 pt-[26px] pb-[22px] flex flex-col justify-between min-w-0">
      <div>
        <div className="flex items-center justify-between mb-[22px] h-[44px]">
          <h1 className="text-[29px] leading-[36px] font-semibold tracking-[-0.02em] text-[#172334]">
            存储概览
          </h1>
          <div className="flex items-center gap-3">
            <span id="refresh-status" className="text-[13px] text-[#748297]">
              刚刚更新
            </span>
            <button
              type="button"
              id="refresh-btn"
              className="btn-quiet"
              onClick={refresh}
            >
              <svg
                id="refresh-icon"
                width="16"
                height="16"
                viewBox="0 0 24 24"
                fill="none"
                stroke="#526176"
                strokeWidth="1.75"
                strokeLinecap="round"
                strokeLinejoin="round"
              >
                {" "}
                <path d="M21 12A9 9 0 1 1 18.36 5.64" />{" "}
                <path d="M21 3V8.5H15.5" />{" "}
              </svg>
              <span>刷新</span>
            </button>
          </div>
        </div>

        <section className="hero-surface h-[262px] px-9 py-7 flex items-center mb-[26px]">
          <div className="w-[55%] flex flex-col justify-center">
            <div className="text-[14.5px] leading-[20px] font-medium text-[#526176]">
              可用存储空间
            </div>
            <div className="mt-1.5 flex items-baseline gap-2">
              <span className="text-[70px] leading-[1.02] font-semibold tracking-[-0.03em] text-[#172334] tabular-nums">
                {compact(free)[0]}
              </span>
              <span className="text-[26px] leading-[1] font-medium text-[#526176]">
                {compact(free)[1]}
              </span>
            </div>
            <div className="mt-2.5 text-[14px] leading-[20px] text-[#526176] tabular-nums">
              {short(total)} 总容量{" "}
              <span className="mx-1 text-[#9BA7B9]">·</span>{" "}
              {short(total - free)} 已使用
            </div>
            <div className="mt-3 flex items-center gap-2 text-[14px] leading-[20px] text-[#526176]">
              <span className="w-[6px] h-[6px] rounded-full bg-[#D99037] shrink-0"></span>
              <span>
                {sys?.path[0]} 盘剩余{" "}
                <span className="font-medium text-[#172334] tabular-nums">
                  {short(sys?.free ?? 0)}
                </span>
                {sys && tight(sys) ? "，建议优先清理" : "，空间充足"}
              </span>
            </div>
            <div className="mt-[18px]">
              <button
                type="button"
                className="btn-primary"
                onClick={() => go(2)}
              >
                <svg
                  width="17"
                  height="17"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="1.85"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                >
                  {" "}
                  <path d="M12 3L13.5 7L17.5 8.5L13.5 10L12 14L10.5 10L6.5 8.5L10.5 7L12 3Z" />{" "}
                  <path d="M5 17.5C5 16.67 5.67 16 6.5 16H17.5C18.33 16 19 16.67 19 17.5V19C19 20.1 18.1 21 17 21H7C5.9 21 5 20.1 5 19V17.5Z" />{" "}
                </svg>
                <span>扫描 {sys?.path[0]} 盘</span>
              </button>
            </div>
          </div>

          <div className="w-[45%] flex items-center justify-center">
            <div className="relative w-[206px] h-[206px] flex items-center justify-center">
              <svg
                id="storage-gauge"
                width="206"
                height="206"
                viewBox="0 0 206 206"
                aria-label="存储使用率仪表"
              >
                {" "}
                <defs>
                  {" "}
                  <radialGradient
                    id="gaugeInnerShadow"
                    cx="50%"
                    cy="50%"
                    r="50%"
                  >
                    {" "}
                    <stop
                      offset="82%"
                      stopColor="#FFFFFF"
                      stopOpacity="1"
                    />{" "}
                    <stop
                      offset="100%"
                      stopColor="#EBF0F7"
                      stopOpacity="0.55"
                    />{" "}
                  </radialGradient>{" "}
                </defs>{" "}
                <circle
                  cx="103"
                  cy="103"
                  r="71"
                  fill="url(#gaugeInnerShadow)"
                  stroke="#EDF1F5"
                  strokeWidth="1"
                />{" "}
                <Ticks value={ratio} amber={!!hover && tight(hover)} />
              </svg>

              <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none pt-0.5">
                <div className="flex items-baseline gap-0.5">
                  <span
                    id="gauge-percent"
                    className="text-[40px] leading-[1] font-semibold tracking-[-0.025em] text-[#172334] tabular-nums"
                  >
                    {ratio}
                  </span>
                  <span className="text-[19px] leading-[1] font-medium text-[#526176]">
                    %
                  </span>
                </div>
                <span
                  id="gauge-label"
                  className="mt-1.5 text-[13.5px] leading-[18px] font-medium text-[#748297]"
                >
                  {hover ? hover.path[0] + " 盘已使用" : "已使用"}
                </span>
              </div>
            </div>
          </div>
        </section>

        <section aria-label="磁盘空间">
          <div className="flex items-baseline justify-between mb-[14px]">
            <h2 className="text-[19px] leading-[26px] font-semibold tracking-[-0.01em] text-[#172334]">
              磁盘空间
            </h2>
            <span className="text-[13px] text-[#748297] tabular-nums">
              {disks.length} 个磁盘
            </span>
          </div>
          <div className="disk-surface overflow-y-auto max-h-[222px]">
            {disks.map((d) => (
              <div
                key={d.path}
                className="disk-row border-b border-[#EDF1F5] last:border-0"
                onMouseEnter={() => setHover(d)}
                onMouseLeave={() => setHover(undefined)}
              >
                <div className="flex items-center gap-3.5 min-w-0">
                  {d.system ? (
                    <svg
                      width="34"
                      height="34"
                      viewBox="0 0 34 34"
                      fill="none"
                      className="shrink-0"
                    >
                      {" "}
                      <rect
                        x="3.5"
                        y="6"
                        width="27"
                        height="22"
                        rx="4.5"
                        fill="#F6F8FB"
                        stroke="#D8E1EC"
                        strokeWidth="1.2"
                      />{" "}
                      <path
                        d="M4.5 7.2H29.5"
                        stroke="#FFFFFF"
                        strokeWidth="1"
                        strokeLinecap="round"
                      />{" "}
                      <path
                        d="M3.5 22H30.5"
                        stroke="#E4EAF2"
                        strokeWidth="1.1"
                      />{" "}
                      <rect
                        x="9"
                        y="10.2"
                        width="4"
                        height="4"
                        rx="0.65"
                        fill="#3478E5"
                      />{" "}
                      <rect
                        x="13.9"
                        y="10.2"
                        width="4"
                        height="4"
                        rx="0.65"
                        fill="#3478E5"
                        fillOpacity="0.78"
                      />{" "}
                      <rect
                        x="9"
                        y="15.1"
                        width="4"
                        height="4"
                        rx="0.65"
                        fill="#3478E5"
                        fillOpacity="0.78"
                      />{" "}
                      <rect
                        x="13.9"
                        y="15.1"
                        width="4"
                        height="4"
                        rx="0.65"
                        fill="#3478E5"
                        fillOpacity="0.56"
                      />{" "}
                      <path
                        d="M8.5 25H16"
                        stroke="#CBD5E1"
                        strokeWidth="1.2"
                        strokeLinecap="round"
                      />{" "}
                      <circle cx="25.5" cy="25" r="1.35" fill="#D99037" />{" "}
                    </svg>
                  ) : (
                    <svg
                      width="34"
                      height="34"
                      viewBox="0 0 34 34"
                      fill="none"
                      className="shrink-0"
                    >
                      {" "}
                      <rect
                        x="3.5"
                        y="6"
                        width="27"
                        height="22"
                        rx="4.5"
                        fill="#F6F8FB"
                        stroke="#D8E1EC"
                        strokeWidth="1.2"
                      />{" "}
                      <path
                        d="M4.5 7.2H29.5"
                        stroke="#FFFFFF"
                        strokeWidth="1"
                        strokeLinecap="round"
                      />{" "}
                      <path
                        d="M3.5 22H30.5"
                        stroke="#E4EAF2"
                        strokeWidth="1.1"
                      />{" "}
                      <rect
                        x="9"
                        y="13.2"
                        width="14"
                        height="2.4"
                        rx="1.2"
                        fill="#9AA7B8"
                        fillOpacity="0.5"
                      />{" "}
                      <path
                        d="M8.5 25H16"
                        stroke="#CBD5E1"
                        strokeWidth="1.2"
                        strokeLinecap="round"
                      />{" "}
                      <circle cx="25.5" cy="25" r="1.35" fill="#349875" />{" "}
                    </svg>
                  )}
                  <div className="min-w-0">
                    <div className="text-[15.5px] leading-[22px] font-semibold text-[#172334]">
                      {label(d, true)}
                    </div>
                    <div className="text-[13px] leading-[18px] text-[#748297] mt-0.5">
                      {d.system ? "Windows 系统" : "本地磁盘"}
                    </div>
                  </div>
                </div>

                <div className="flex flex-col gap-2.5">
                  <div className="flex items-baseline justify-between text-[13.5px] leading-[18px] tabular-nums">
                    <span className="text-[#526176]">
                      已使用 {short(d.total - d.free)} / {short(d.total)}
                    </span>
                    <span className="font-semibold text-[#172334]">
                      {percent(d) + "%"}
                    </span>
                  </div>
                  <div className="w-full h-[7.5px] rounded-full bg-[#E8EDF4] overflow-hidden">
                    <div
                      className="h-full rounded-full"
                      style={{
                        width: 100 - (100 * d.free) / d.total + "%",
                        background: tight(d)
                          ? "linear-gradient(90deg,#E2A14F,#D99037)"
                          : "linear-gradient(90deg,#5798F4,#3478E5)",
                      }}
                    />
                  </div>
                </div>

                <div className="pl-2">
                  <div className="text-[15px] leading-[21px] font-semibold text-[#172334] tabular-nums">
                    {short(d.free)} 可用
                  </div>
                  <div className="mt-1 flex items-center gap-1.5">
                    {tight(d) ? (
                      <>
                        <span className="w-[5.5px] h-[5.5px] rounded-full bg-[#D99037] shrink-0"></span>
                        <span className="text-[12.5px] leading-[16px] font-medium text-[#B27022]">
                          空间偏紧
                        </span>
                      </>
                    ) : (
                      <>
                        <span className="w-[5.5px] h-[5.5px] rounded-full bg-[#349875] shrink-0"></span>
                        <span className="text-[12.5px] leading-[16px] font-medium text-[#2B8465]">
                          空间充足
                        </span>
                      </>
                    )}
                  </div>
                </div>

                <div className="flex justify-end">
                  <button
                    type="button"
                    className="btn-analyze"
                    onClick={() => analyze(d.path)}
                  >
                    <span>分析</span>
                    <svg
                      width="13"
                      height="13"
                      viewBox="0 0 16 16"
                      fill="none"
                      stroke="currentColor"
                      strokeWidth="1.6"
                      strokeLinecap="round"
                      strokeLinejoin="round"
                    >
                      {" "}
                      <path d="M3.5 8H12.5M9 4.5L12.5 8L9 11.5" />{" "}
                    </svg>
                  </button>
                </div>
              </div>
            ))}
          </div>
        </section>
      </div>

      <footer className="pt-4 border-t border-[#EDF1F5] flex items-center justify-between">
        <div className="flex items-center gap-2.5 text-[14px] leading-[20px]">
          <svg
            width="16"
            height="16"
            viewBox="0 0 24 24"
            fill="none"
            aria-hidden="true"
          >
            {" "}
            <circle
              cx="12"
              cy="12"
              r="9.5"
              fill="#349875"
              fillOpacity="0.14"
            />{" "}
            <path
              d="M8.4 12.2L10.8 14.6L15.8 9.5"
              stroke="#349875"
              strokeWidth="1.85"
              strokeLinecap="round"
              strokeLinejoin="round"
            />{" "}
          </svg>
          <span className="font-medium text-[#172334]">最近清理</span>
          {last ? (
            <>
              <span className="text-[#526176]">
                释放了{" "}
                <strong className="font-semibold text-[#172334] tabular-nums">
                  {fmt(last?.size ?? 0)}
                </strong>{" "}
                空间
              </span>
              <span className="text-[#B8C3D1]">·</span>
              <span className="text-[13px] text-[#748297] tabular-nums">
                {last?.time}
              </span>
            </>
          ) : (
            <span>暂无清理记录</span>
          )}
        </div>
        <button
          type="button"
          className="inline-flex items-center gap-1 text-[13.5px] font-medium text-[#3478E5] hover:text-[#2866CC] transition-colors duration-150 cursor-pointer"
          onClick={() => go(6)}
        >
          <span>查看记录</span>
          <svg
            width="14"
            height="14"
            viewBox="0 0 16 16"
            fill="none"
            stroke="currentColor"
            strokeWidth="1.6"
            strokeLinecap="round"
            strokeLinejoin="round"
          >
            {" "}
            <path d="M3.5 8H12.5M9 4.5L12.5 8L9 11.5" />{" "}
          </svg>
        </button>
      </footer>
    </main>
  );
}
