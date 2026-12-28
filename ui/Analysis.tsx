import { useEffect, useState } from "react";
import { invoke } from "@tauri-apps/api/core";
import {
  Disk,
  Item,
  Tree,
  parts,
  short,
  fmt,
  label,
  row,
  Picker,
  Empty,
  Notice,
} from "./shared";
const colors = [
  "#BCD7F8",
  "#A9CAF3",
  "#BCE5DE",
  "#C7E8D6",
  "#F5D7AC",
  "#D8D1F1",
  "#E9CCD7",
  "#DCE5EF",
  "#E6ECF3",
];
function layout(items: Item[]) {
  let x = 0,
    y = 0,
    w = 602,
    h = 420;
  const size = items.reduce((a, b) => a + b.size, 0) || 1;
  const areas = items.map((n) => (n.size * 602 * 420) / size);
  const boxes = [];
  for (let i = 0; i < areas.length;) {
    const side = Math.min(w, h),
      vertical = w >= h;
    let sum = 0,
      best = Infinity,
      j = i;
    for (; j < areas.length; j++) {
      const s = sum + areas[j],
        worst = Math.max(
          (side ** 2 * areas[i]) / s ** 2,
          s ** 2 / (side ** 2 * areas[j]),
        );
      if (worst > best) break;
      best = worst;
      sum = s;
    }
    const width = sum / side;
    let offset = 0;
    for (; i < j; i++) {
      const length = areas[i] / width;
      boxes.push({
        left: x + 2 + (vertical ? 0 : offset),
        top: y + 2 + (vertical ? offset : 0),
        width: Math.max(0, (vertical ? width : length) - 4),
        height: Math.max(0, (vertical ? length : width) - 4),
      });
      offset += length;
    }
    if (vertical) {
      x += width;
      w -= width;
    } else {
      y += width;
      h -= width;
    }
  }
  return boxes;
}
export function Analysis({
  disks,
  path,
  navigate,
}: {
  disks: Disk[];
  path: string;
  navigate: (s: string) => void;
}) {
  const [tick, bump] = useState(0),
    [data, set] = useState<Tree>(),
    [error, fail] = useState(""),
    [count, progress] = useState(0),
    [mode, change] = useState(0),
    [query, search] = useState(""),
    [picked, choose] = useState<Item>();
  const disk = disks.find((d) => path.startsWith(d.path)) ?? disks[0];
  const reload = () => bump((x) => x + 1);
  const switchDisk = (s: string) => {
    search("");
    navigate(s);
  };
  const up = () =>
    switchDisk(path.slice(0, path.slice(0, -1).lastIndexOf("\\") + 1));
  useEffect(() => {
    let live = true;
    set(undefined);
    fail("");
    progress(0);
    choose(undefined);
    const timer = setInterval(
      () => invoke<number>("progress").then((n) => live && progress(n)),
      450,
    );
    invoke<Tree>("analyze", { path })
      .then((r) => live && set(r))
      .catch((e) => live && fail(String(e)))
      .finally(() => clearInterval(timer));
    return () => {
      live = false;
      clearInterval(timer);
      void invoke("cancel");
    };
  }, [path, tick]);
  if (error)
    return (
      <main className="flex flex-col flex-1 p-9">
        <div className="flex gap-4">
          {disks.map((d) => (
            <button
              key={d.path}
              className="btn-quiet"
              onClick={() => switchDisk(d.path)}
            >
              {label(d)}
            </button>
          ))}
        </div>
        <Notice title={error} action={reload} />
      </main>
    );
  if (!data)
    return (
      <Notice
        loading
        title={
          "正在分析 " + path + " · 已检查 " + count.toLocaleString() + " 项"
        }
        text="取消分析"
        action={() => invoke("cancel")}
      />
    );
  const list = (mode === 2 ? data.large : data.items).filter((x) =>
    x.name.toLowerCase().includes(query.toLowerCase()),
  );
  const positive = list.filter((x) => x.size > 0);
  const nodes =
    positive.length > 9
      ? [
          ...positive.slice(0, 8),
          {
            name: "其他",
            size: positive.slice(8).reduce((a, b) => a + b.size, 0),
            path: "",
            time: "—",
            dir: false,
          },
        ]
      : positive;
  const shown = mode ? list : nodes,
    f = shown.find((x) => x.path === picked?.path) ?? shown[0];
  const share = (n: Item) =>
    ((n.size * 100) / (data.size || 1)).toFixed(1) + "%";
  const enter = (n: Item) => {
    if (n.dir) switchDisk(n.path + "\\");
    else if (!n.path) change(1);
  };
  const open = () =>
    invoke("reveal", {
      path: f.dir ? f.path : f.path.slice(0, f.path.lastIndexOf("\\") + 1),
    }).catch((e) => fail(String(e)));
  const boxes = layout(nodes);
  const chart = !shown.length ? (
    <Empty />
  ) : mode ? (
    <div className="overflow-auto h-full w-full quiet-scroll">
      {shown.map((x) => (
        <div
          key={x.path}
          {...row(() => choose(x))}
          title={x.path}
          onDoubleClick={() => enter(x)}
          className={"pair px-3 " + (f === x ? "bg-blue-50" : "")}
        >
          <span className="truncate">
            {x.dir ? "▸ " : ""}
            {x.name}
          </span>
          <span className="shrink-0">
            {fmt(x.size)} · {share(x)}
          </span>
        </div>
      ))}
    </div>
  ) : (
    <div className="relative w-[602px] h-[420px]">
      {nodes.map((x, k) => {
        const box = boxes[k],
          small = box.width < 140 || box.height < 120,
          tiny = box.width < 82 || box.height < 57;
        return (
          <div
            key={x.path}
            {...row(() => choose(x))}
            title={x.name + " · " + fmt(x.size) + " · " + share(x)}
            onMouseEnter={() => choose(x)}
            onDoubleClick={() => enter(x)}
            className="tm-node"
            style={{
              ...box,
              background: colors[k],
              color: k < 2 ? "#153961" : "#273646",
              borderRadius: small ? 8 : 11,
              padding: tiny ? 7 : small ? "10px 12px" : "14px 16px",
              boxSizing: "border-box",
              border: f === x ? "2px solid #3478E5" : "1px solid #ffffff77",
              fontSize: tiny ? 11 : small ? 13 : 15,
            }}
          >
            <div className="font-semibold truncate">{x.name}</div>
            {!tiny && (
              <div className="mt-1 flex items-center gap-2 text-[13px]">
                <span>
                  {small && (box.height < 90 || box.width < 130)
                    ? short(x.size)
                    : fmt(x.size)}
                </span>
                {box.width > 120 && box.height > 93 && (
                  <span className="opacity-75 text-xs">{share(x)}</span>
                )}
              </div>
            )}
          </div>
        );
      })}
    </div>
  );
  return (
    <main className="flex-1 min-w-0 bg-[#FAFBFD] px-[36px] pt-[22px] pb-[16px] flex flex-col">
      <div className="flex items-center justify-between h-[40px] shrink-0">
        <h1 className="text-[28px] leading-[36px] font-semibold tracking-[-0.02em] text-[#172334]">
          空间分析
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
          <span>重新分析</span>
        </button>
      </div>
      <div className="mt-3 h-[38px] flex items-center justify-between gap-3 shrink-0">
        <div className="flex items-center gap-2.5 min-w-0">
          <div className="relative">
            <button type="button" className="quiet-select shrink-0">
              <svg
                width="16"
                height="16"
                viewBox="0 0 24 24"
                fill="none"
                stroke="#526176"
                strokeWidth="1.75"
              >
                <rect x="3.5" y="5" width="17" height="14" rx="2.5" />
                <path d="M3.5 14.5H20.5" />
                <circle
                  cx="16.5"
                  cy="17"
                  r="0.8"
                  fill="#349875"
                  stroke="none"
                />
              </svg>
              <span>{label(disk)}</span>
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
            <Picker {...{ disks, disk, switchDisk }} />
          </div>
          <div className="flex items-center gap-1.5 text-[13px] text-[#657489] px-2.5 h-[38px] rounded-[10px] bg-white border border-[#E7ECF2] min-w-0">
            <span>此电脑</span>
            <span className="text-[#94A3B8]">/</span>
            <span className="font-medium text-[#172334] truncate">
              {label(disk) + path.slice(2, -1)}
            </span>
          </div>
          <button
            onClick={up}
            disabled={path.length <= 3}
            type="button"
            className="btn-quiet !h-[38px] shrink-0"
          >
            <svg
              width="14"
              height="14"
              viewBox="0 0 16 16"
              fill="none"
              stroke="currentColor"
              strokeWidth="1.7"
              strokeLinecap="round"
              strokeLinejoin="round"
            >
              <path d="M8 12.5V3.5M4 7.5L8 3.5L12 7.5" />
            </svg>
            <span>上一级</span>
          </button>
        </div>
        <div className="relative w-[220px] shrink-0">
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
            placeholder="筛选文件或目录"
          />
        </div>
      </div>
      <div className="mt-2.5 h-[34px] flex items-center justify-between shrink-0">
        <div className="seg-wrap">
          <button
            type="button"
            className={mode === 0 ? "seg-btn active" : "seg-btn"}
            onClick={() => change(0)}
          >
            空间地图
          </button>
          <button
            type="button"
            className={mode === 1 ? "seg-btn active" : "seg-btn"}
            onClick={() => change(1)}
          >
            目录概览
          </button>
          <button
            type="button"
            className={mode === 2 ? "seg-btn active" : "seg-btn"}
            onClick={() => change(2)}
          >
            大文件
          </button>
        </div>
        <div className="text-[12.5px] text-[#657489] tabular-nums">
          按文件逻辑大小统计 · 已分析 {fmt(data.size)}
        </div>
      </div>
      <section className="mt-2.5 workspace-surface flex-1 min-h-0 grid grid-cols-[69fr_31fr] overflow-hidden">
        <div className="p-[14px] min-h-0 overflow-hidden border-r border-[#EDF1F5] flex items-center justify-center bg-[#FFFFFF]">
          {chart}
        </div>
        {f && (
          <aside className="px-[22px] py-[20px] flex flex-col justify-between min-h-0 bg-[#FFFFFF]">
            <div>
              <div className="text-[12.5px] font-medium text-[#657489]">
                所选项目
              </div>
              <div className="mt-3 flex items-center gap-2.5">
                <div className="w-[34px] h-[34px] rounded-[9px] bg-[#EFF5FE] border border-[#D7E5FB] flex items-center justify-center shrink-0">
                  <svg
                    width="18"
                    height="18"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="#3478E5"
                    strokeWidth="1.8"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                  >
                    <path d="M3.5 7C3.5 5.9 4.4 5 5.5 5H9.6L11.4 7.2H18.5C19.6 7.2 20.5 8.1 20.5 9.2V17C20.5 18.1 19.6 19 18.5 19H5.5C4.4 19 3.5 18.1 3.5 17V7Z" />
                  </svg>
                </div>
                <h3 className="text-[18px] leading-[24px] font-semibold text-[#172334] truncate">
                  {f.name}
                </h3>
              </div>
              <div className="mt-4">
                <div className="text-[28px] leading-[34px] font-semibold text-[#172334] tabular-nums">
                  {parts(f.size)[0]}{" "}
                  <span className="text-[16px] font-medium text-[#526176]">
                    {parts(f.size)[1]}
                  </span>
                </div>
                <div className="mt-1 text-[12.5px] text-[#657489] tabular-nums">
                  占当前分析结果 {share(f)}
                </div>
                <div className="mt-2.5 h-[6px] w-full rounded-full bg-[#EDF1F5] overflow-hidden">
                  <div
                    className="h-full rounded-full bg-[#3478E5]"
                    style={{ width: share(f) }}
                  ></div>
                </div>
              </div>
              <div className="mt-5 pt-4 border-t border-[#EDF1F5] space-y-3 text-[13px]">
                <div className="flex items-center justify-between">
                  <span className="text-[#657489]">项目类型</span>
                  <span className="font-medium text-[#172334]">
                    {f.dir ? "文件夹" : "文件"}
                  </span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-[#657489]">所在位置</span>
                  <span className="font-mono text-[12.5px] text-[#172334]">
                    {f.path}
                  </span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-[#657489]">修改时间</span>
                  <span className="font-medium text-[#172334] tabular-nums">
                    {f.time}
                  </span>
                </div>
              </div>
            </div>
            <div className="p-3 rounded-[10px] bg-[#F5F8FC] border border-[#E7ECF2] text-[12px] leading-[17px] text-[#657489]">
              点击或悬停左侧区块可切换查看目录占比，双击可直接进入下一级。
            </div>
          </aside>
        )}
      </section>
      <footer className="h-[56px] pt-3 border-t border-[#EDF1F5] flex items-center justify-between shrink-0">
        <div className="flex items-center gap-2 text-[13.5px] text-[#526176] tabular-nums">
          <span className="w-2 h-2 rounded-full bg-[#349875]"></span>
          <span className="font-medium text-[#172334]">已完成分析</span>
          <span className="text-[#CBD5E1]">·</span>
          <span>
            {data.items.length} 个项目 · {fmt(data.size)}{" "}
            {data.skipped > 0 && " · 跳过 " + data.skipped + " 项"}
          </span>
        </div>
        <div className="flex items-center gap-2.5">
          <button
            disabled={!f?.path}
            onClick={open}
            type="button"
            className="btn-quiet"
          >
            <span>打开所在位置</span>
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
              <path d="M5 11L11 5M6.5 5H11V9.5" />
            </svg>
          </button>
          <button
            disabled={!f?.dir}
            onClick={() => enter(f)}
            type="button"
            className="btn-primary"
          >
            <span>进入所选目录</span>
            <svg
              width="15"
              height="15"
              viewBox="0 0 16 16"
              fill="none"
              stroke="currentColor"
              strokeWidth="1.8"
              strokeLinecap="round"
              strokeLinejoin="round"
            >
              <path d="M3.5 8H12.5M8.5 4L12.5 8L8.5 12" />
            </svg>
          </button>
        </div>
      </footer>
    </main>
  );
}
