import React, { useEffect, useRef, type ReactNode } from "react";

export type Disk = {
  path: string;
  system: boolean;
  total: number;
  free: number;
};
export type Item = {
  name: string;
  path: string;
  time: string;
  size: number;
  dir: boolean;
};
export type Group = {
  name: string;
  path: string;
  rule: string;
  size: number;
  count: number;
  level: number;
  samples: Item[];
};
export type Plan = { id: number; items: Group[] };
export type Log = {
  name: string;
  path: string;
  size: number;
  time: string;
  skipped: number;
  details: { name: string; size: number; skipped: number }[];
  warning?: string;
};
export type Software = {
  name: string;
  vendor: string;
  version: string;
  path: string;
  date: string;
  scope: string;
  size: number;
};
export type Tree = {
  items: Item[];
  large: Item[];
  size: number;
  skipped: number;
};
export type Action = () => void;
export type Go = (page: number) => void;
export function parts(n: number, round = false) {
  let i = 0;
  while (n >= 1024 && i < 4) {
    n /= 1024;
    i++;
  }
  return [
    n.toFixed(!i ? 0 : round ? 0 : i >= 3 ? 2 : 1),
    ["B", "KB", "MB", "GB", "TB"][i],
  ];
}
export const compact = (n: number) => parts(n, true),
  short = (n: number) => compact(n).join(" "),
  fmt = (n: number) => parts(n).join(" ");
export const tight = (d: Disk) => d.free / d.total < 0.2,
  percent = (d: Disk) => Math.round(100 - (100 * d.free) / d.total);
export const label = (d: Disk, paren = false) =>
  (d.system ? "系统盘 " : "数据盘 ") +
  (paren ? "(" + d.path.slice(0, 2) + ")" : d.path.slice(0, 2));
export const row = (act: Action) => ({
  tabIndex: 0,
  role: "button",
  onClick: act,
  onKeyDown: (e: React.KeyboardEvent) => {
    if (e.currentTarget === e.target && ["Enter", " "].includes(e.key)) {
      e.preventDefault();
      act();
    }
  },
});
export function Picker({
  disks,
  disk,
  switchDisk,
}: {
  disks: Disk[];
  disk: Disk;
  switchDisk: (x: string) => void;
}) {
  return (
    <select
      aria-label="选择磁盘"
      className="absolute inset-0 w-full opacity-0"
      value={disk.path}
      onChange={(e) => switchDisk(e.target.value)}
    >
      {disks.map((d) => (
        <option key={d.path} value={d.path}>
          {label(d)}
        </option>
      ))}
    </select>
  );
}
export function Empty() {
  return <p className="p-8 text-center text-slate-500">暂无匹配项目</p>;
}
export function Notice({
  title,
  action,
  text = "重试",
  loading = false,
}: {
  title: string;
  action?: Action;
  text?: string;
  loading?: boolean;
}) {
  return (
    <main className="flex-1 flex flex-col items-center justify-center gap-6">
      {loading && <div className="wait" />}
      <h2 className="text-lg">{title}</h2>
      {action && (
        <button className="btn-quiet" onClick={action}>
          {text}
        </button>
      )}
    </main>
  );
}
export function Dialog({
  close,
  title,
  children,
  ok,
  submit,
}: {
  close: Action;
  title: string;
  children: ReactNode;
  ok?: string;
  submit?: Action;
}) {
  const d = useRef<HTMLDialogElement>(null);
  useEffect(() => {
    d.current?.showModal();
  }, []);
  return (
    <dialog
      style={{ width: title === "清理前，再确认一下" ? 520 : ok ? 504 : 690 }}
      ref={d}
      onCancel={close}
      aria-label={title}
    >
      <h2 className="text-xl font-semibold mb-3">{title}</h2>
      <section>{children}</section>
      <div className="flex gap-3 mt-6 justify-end">
        <button autoFocus className="btn-quiet" onClick={close}>
          {submit ? "取消" : "关闭"}
        </button>
        {submit && (
          <button className="btn-primary" onClick={submit}>
            {ok}
          </button>
        )}
      </div>
    </dialog>
  );
}
export function Ticks({ value, amber }: { value: number; amber: boolean }) {
  return (
    <>
      {Array.from({ length: 100 }, (_, i) => {
        const palette = amber
          ? [
              [232, 168, 84],
              [217, 144, 55],
              [194, 120, 34],
            ]
          : [
              [87, 152, 244],
              [52, 120, 229],
              [40, 104, 213],
            ];
        const t = (i * 2) / Math.max(1, value - 1),
          index = t < 1 ? 0 : 1;
        const color =
          "rgb(" +
          palette[index]
            .map((v, k) =>
              Math.round(v + (palette[index + 1][k] - v) * (t - index)),
            )
            .join(",") +
          ")";
        const major = i % 10 === 0,
          mid = i % 5 === 0;
        return (
          <line
            key={i}
            transform={"rotate(" + i * 3.6 + " 103 103)"}
            x1="103"
            y1={7 + (major ? 18.5 : mid ? 15 : 12)}
            x2="103"
            y2="7"
            strokeWidth={major ? 2.75 : mid ? 2.4 : 2.15}
            strokeLinecap="round"
            stroke={i >= value ? "#E2E9F2" : color}
          />
        );
      })}
      {!!value && (
        <circle
          transform={"rotate(" + value * 3.6 + " 103 103)"}
          cx="103"
          cy="32"
          r="4.2"
          fill={amber ? "#D99037" : "#3478E5"}
          stroke="#fff"
          strokeWidth="1.8"
        />
      )}
    </>
  );
}
export function SmallGauge({ value }: { value: number }) {
  return (
    <svg width="116" height="116" viewBox="0 0 116 116">
      <circle cx="58" cy="58" r="38.976" fill="#fff" stroke="#edf1f5" />
      {Array.from({ length: 100 }, (_, i) => (
        <line
          key={i}
          transform={"rotate(" + i * 3.6 + " 58 58)"}
          x1="58"
          x2="58"
          y1={i % 10 ? 10.88 : 14.73}
          y2="4.06"
          strokeWidth={i % 10 ? 1.45 : 1.9}
          strokeLinecap="round"
          stroke={i < value ? "#3478E5" : "#E2E9F2"}
        />
      ))}
    </svg>
  );
}
