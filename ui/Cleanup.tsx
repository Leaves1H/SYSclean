import { useEffect, useState, type CSSProperties } from "react";
import { invoke } from "@tauri-apps/api/core";
import {
  Disk,
  Plan,
  Log,
  Action,
  Go,
  parts,
  fmt,
  percent,
  label,
  row,
  Picker,
  Notice,
  Dialog,
  SmallGauge,
} from "./shared";
const levels = ["安全清理", "谨慎清理", "不可清理"],
  tones = ["#287A5D", "#98601D", "#748297"];
export function Cleanup({
  system,
  disks,
  refresh,
  go,
}: {
  system: boolean;
  disks: Disk[];
  refresh: Action;
  go: Go;
}) {
  const [path, switchDisk] = useState(disks[0].path),
    [tick, bump] = useState(0),
    [plan, set] = useState<Plan>(),
    [focus, setFocus] = useState(0),
    [selected, pick] = useState<number[]>([]),
    [error, fail] = useState(""),
    [panel, modal] = useState(""),
    [result, done] = useState<Log>();
  const disk = disks.find((d) => d.path === path) ?? disks[0];
  const reload = () => bump((x) => x + 1);
  useEffect(() => {
    let active = true;
    set(undefined);
    fail("");
    pick([]);
    setFocus(0);
    invoke<Plan>("scan", { path: disk.path })
      .then((p) => {
        if (active) {
          set(p);
          pick(p.items.flatMap((x, i) => (x.level === 0 ? [i] : [])));
        }
      })
      .catch((e) => active && fail(String(e)));
    const key = (e: KeyboardEvent) => {
      if (e.key === "F5") {
        e.preventDefault();
        if (
          !document.querySelector("dialog[open]") &&
          !document.querySelector(".busy")
        )
          reload();
      }
    };
    window.addEventListener("keydown", key);
    return () => {
      active = false;
      window.removeEventListener("keydown", key);
    };
  }, [disk.path, tick]);
  if (error) return <Notice title={error} action={reload} />;
  if (!plan)
    return (
      <main className="flex-1 bg-[#FAFBFD] px-9 pt-[22px] pb-[18px] flex flex-col min-w-0 min-h-0">
        <div className="flex items-center justify-between mb-[16px] h-[42px] shrink-0">
          <h1 className="text-[28px] leading-[36px] font-semibold tracking-[-0.02em] text-[#172334]">
            {system ? "系统盘清理" : "其他磁盘清理"}
          </h1>
          <button type="button" className="btn-quiet" disabled>
            <svg
              width="16"
              height="16"
              viewBox="0 0 24 24"
              fill="none"
              stroke="#526176"
              strokeWidth="1.75"
              strokeLinecap="round"
              strokeLinejoin="round"
            >
              <path d="M21 12A9 9 0 1 1 18.36 5.64" />
              <path d="M21 3V8.5H15.5" />
            </svg>
            <span>重新扫描</span>
          </button>
        </div>

        <section className="hero-surface h-[144px] px-7 py-4 flex items-center justify-between mb-[18px] shrink-0">
          <div className="w-[36%] flex flex-col justify-center">
            <div className="text-[13px] font-medium text-[#526176]">
              {label(disk)}
            </div>
            <div className="mt-1 flex items-baseline gap-1.5">
              <span className="text-[48px] leading-[1.02] font-semibold tracking-[-0.03em] text-[#172334] tabular-nums">
                —
              </span>
            </div>
            <div className="mt-1.5 text-[13px] text-[#657489]">正在扫描…</div>
          </div>

          <div className="h-[80px] w-[1px] bg-[#EDF1F5]"></div>

          <div className="w-[36%] pl-7 flex flex-col justify-center">
            <div className="text-[13px] font-medium text-[#657489]">
              扫描状态
            </div>
            <div className="mt-1 flex items-baseline gap-1.5">
              <span className="text-[28px] leading-[1.1] font-semibold tracking-[-0.02em] text-[#526176] tabular-nums">
                检查中
              </span>
            </div>
            <div className="mt-1.5 flex items-center gap-1.5 text-[13px] font-medium text-[#657489]">
              <span className="w-[6px] h-[6px] rounded-full bg-[#3478E5]"></span>
              <span>正在检查可处理的临时文件与缓存</span>
            </div>
          </div>

          <div className="w-[24%] flex items-center justify-center pr-4">
            <div
              className="relative flex items-center justify-center"
              style={{ width: "116px", height: "116px" }}
            >
              <SmallGauge value={0} />
              <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none">
                <svg
                  width="20"
                  height="20"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="#3478E5"
                  strokeWidth="1.8"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                >
                  <path d="M12 3L13.4 6.6L17 8L13.4 9.4L12 13L10.6 9.4L7 8L10.6 6.6L12 3Z" />
                </svg>
                <span className="mt-1 text-[11px] text-[#657489]">扫描中</span>
              </div>
            </div>
          </div>
        </section>

        <section className="workspace-surface flex-1 min-h-0 grid grid-cols-[65%_35%] overflow-hidden mb-[16px]">
          <div className="flex flex-col min-h-0 border-r border-[#EDF1F5]">
            <div className="px-5 h-[44px] border-b border-[#EDF1F5] flex items-center justify-between shrink-0">
              <h2 className="text-[17px] font-semibold text-[#172334]">
                扫描项目
              </h2>
              <button
                type="button"
                className="inline-flex items-center gap-1.5 text-[13px] font-medium text-[#94A3B8] cursor-not-allowed"
                disabled
              >
                <svg
                  width="14"
                  height="14"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="1.9"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                >
                  <path d="M12 3L5 6V11.5C5 16.2 8 20.2 12 21.5C16 20.2 19 16.2 19 11.5V6L12 3Z" />
                  <path d="M9 12L11 14L15 10" />
                </svg>
                <span>仅选安全项</span>
              </button>
            </div>
            <div className="grid grid-cols-[30px_1fr_102px_86px] items-center gap-2.5 px-5 h-[32px] border-b border-[#EDF1F5] text-[12.5px] font-medium text-[#657489] shrink-0 bg-[#F8FAFC]">
              <span></span>
              <span>项目名称</span>
              <span>清理等级</span>
              <span className="text-right">可释放</span>
            </div>
            <div className="flex-1 overflow-y-auto quiet-scroll">
              <div className="clean-row" style={{ cursor: "default" }}>
                <div className="flex justify-center">
                  <div className="w-[16px] h-[16px] rounded-[4px] bg-[#EDF1F5]"></div>
                </div>
                <div>
                  <div
                    className="h-[11px] rounded-full bg-[#EDF1F5]"
                    style={{ width: "148px" }}
                  ></div>
                </div>
                <div>
                  <div className="h-[10px] w-[58px] rounded-full bg-[#F2F5F9]"></div>
                </div>
                <div className="flex justify-end">
                  <div className="h-[10px] w-[48px] rounded-full bg-[#F2F5F9]"></div>
                </div>
              </div>
              <div className="clean-row" style={{ cursor: "default" }}>
                <div className="flex justify-center">
                  <div className="w-[16px] h-[16px] rounded-[4px] bg-[#EDF1F5]"></div>
                </div>
                <div>
                  <div
                    className="h-[11px] rounded-full bg-[#EDF1F5]"
                    style={{ width: "124px" }}
                  ></div>
                </div>
                <div>
                  <div className="h-[10px] w-[58px] rounded-full bg-[#F2F5F9]"></div>
                </div>
                <div className="flex justify-end">
                  <div className="h-[10px] w-[48px] rounded-full bg-[#F2F5F9]"></div>
                </div>
              </div>
              <div className="clean-row" style={{ cursor: "default" }}>
                <div className="flex justify-center">
                  <div className="w-[16px] h-[16px] rounded-[4px] bg-[#EDF1F5]"></div>
                </div>
                <div>
                  <div
                    className="h-[11px] rounded-full bg-[#EDF1F5]"
                    style={{ width: "96px" }}
                  ></div>
                </div>
                <div>
                  <div className="h-[10px] w-[58px] rounded-full bg-[#F2F5F9]"></div>
                </div>
                <div className="flex justify-end">
                  <div className="h-[10px] w-[48px] rounded-full bg-[#F2F5F9]"></div>
                </div>
              </div>
              <div className="clean-row" style={{ cursor: "default" }}>
                <div className="flex justify-center">
                  <div className="w-[16px] h-[16px] rounded-[4px] bg-[#EDF1F5]"></div>
                </div>
                <div>
                  <div
                    className="h-[11px] rounded-full bg-[#EDF1F5]"
                    style={{ width: "136px" }}
                  ></div>
                </div>
                <div>
                  <div className="h-[10px] w-[58px] rounded-full bg-[#F2F5F9]"></div>
                </div>
                <div className="flex justify-end">
                  <div className="h-[10px] w-[48px] rounded-full bg-[#F2F5F9]"></div>
                </div>
              </div>
              <div className="clean-row" style={{ cursor: "default" }}>
                <div className="flex justify-center">
                  <div className="w-[16px] h-[16px] rounded-[4px] bg-[#EDF1F5]"></div>
                </div>
                <div>
                  <div
                    className="h-[11px] rounded-full bg-[#EDF1F5]"
                    style={{ width: "140px" }}
                  ></div>
                </div>
                <div>
                  <div className="h-[10px] w-[58px] rounded-full bg-[#F2F5F9]"></div>
                </div>
                <div className="flex justify-end">
                  <div className="h-[10px] w-[48px] rounded-full bg-[#F2F5F9]"></div>
                </div>
              </div>
              <div className="clean-row" style={{ cursor: "default" }}>
                <div className="flex justify-center">
                  <div className="w-[16px] h-[16px] rounded-[4px] bg-[#EDF1F5]"></div>
                </div>
                <div>
                  <div
                    className="h-[11px] rounded-full bg-[#EDF1F5]"
                    style={{ width: "88px" }}
                  ></div>
                </div>
                <div>
                  <div className="h-[10px] w-[58px] rounded-full bg-[#F2F5F9]"></div>
                </div>
                <div className="flex justify-end">
                  <div className="h-[10px] w-[48px] rounded-full bg-[#F2F5F9]"></div>
                </div>
              </div>
            </div>
          </div>
          <aside className="px-[22px] py-[18px] overflow-y-auto quiet-scroll bg-[#FFFFFF]">
            <div className="h-full flex flex-col justify-center items-center text-center gap-2">
              <div className="text-[13.5px] font-medium text-[#526176]">
                正在读取清理项目…
              </div>
              <div className="text-[12.5px] text-[#748297]">
                扫描完成后将展示匹配规则与文件样本
              </div>
            </div>
          </aside>
        </section>

        <footer className="h-[56px] pt-3 border-t border-[#EDF1F5] flex items-center justify-between shrink-0">
          <div className="flex items-center gap-2.5">
            <span className="text-[14.5px] font-semibold text-[#748297]">
              已选 —
            </span>
          </div>
          <button type="button" className="btn-primary" disabled>
            <span>预览并清理</span>
            <svg
              width="15"
              height="15"
              viewBox="0 0 16 16"
              fill="none"
              stroke="currentColor"
              strokeWidth="1.75"
              strokeLinecap="round"
              strokeLinejoin="round"
            >
              <path d="M3.5 8H12.5M9 4.5L12.5 8L9 11.5" />
            </svg>
          </button>
        </footer>
      </main>
    );
  const items = plan.items,
    f = items[focus],
    chosen = selected.map((i) => items[i]),
    sum = chosen.reduce((s, x) => s + x.size, 0),
    total = items.reduce((s, x) => s + x.size, 0),
    ratio = Math.round((sum * 100) / (total || 1)),
    locked = items.filter((x) => x.level === 2).length;
  const summary = chosen.length
      ? chosen.length +
        " 项 · " +
        (chosen.some((x) => x.level === 1) ? "含谨慎项目" : "仅含安全项")
      : "尚未选择项目",
    hint = !chosen.length
      ? total
        ? "请先检查并选择需要清理的项目"
        : "暂无可清理内容"
      : locked + " 项受保护或不可访问";
  function toggle(i: number) {
    setFocus(i);
    pick(
      selected.includes(i) ? selected.filter((k) => k !== i) : [...selected, i],
    );
  }
  function safe() {
    pick(items.flatMap((x, i) => (x.level === 0 ? [i] : [])));
  }
  const close = () => modal("");
  const run = () => {
    modal("busy");
    invoke<Log>("clean", { id: plan.id, selected })
      .then((r) => {
        done(r);
        modal("result");
        refresh();
      })
      .catch((e) => {
        fail(String(e));
        close();
      });
  };
  if (panel === "result" && result)
    return (
      <main className="flex-1 bg-[#FAFBFD] px-9 pt-[22px] pb-[18px] flex flex-col justify-between min-w-0 min-h-0">
        <div>
          <div className="flex items-center justify-between mb-[16px] h-[42px]">
            <h1 className="text-[28px] leading-[36px] font-semibold tracking-[-0.02em] text-[#172334]">
              {result.skipped ? "部分未处理" : "清理完成"}
            </h1>
          </div>

          <section className="hero-surface-done h-[160px] px-8 py-5 flex items-center justify-between mb-[16px]">
            <div>
              <div className="text-[14px] font-medium text-[#287A5D]">
                {result.skipped
                  ? "部分文件已跳过，请核对明细。"
                  : "清理完成，空间焕新。"}
              </div>
              <div className="mt-1.5 flex items-baseline gap-2">
                <span className="text-[22px] font-medium text-[#526176]">
                  约
                </span>
                <span className="text-[50px] leading-[1.02] font-semibold tracking-[-0.03em] text-[#172334] tabular-nums">
                  {parts(result.size)[0]}
                </span>
                <span className="text-[22px] font-medium text-[#526176]">
                  {parts(result.size)[1]}
                </span>
                <span className="ml-1.5 text-[14px] text-[#657489]">
                  本次释放空间
                </span>
              </div>
              <div className="mt-2.5 text-[13.5px] text-[#526176] tabular-nums">
                {result.details.length} 个项目已处理 · 跳过或失败{" "}
                {result.skipped} 项
              </div>
            </div>
            <div className="mr-3">
              <div
                className="relative flex items-center justify-center"
                style={{ width: "116px", height: "116px" }}
              >
                <SmallGauge value={100} />
                <div className="absolute inset-0 flex items-center justify-center">
                  <svg
                    width="32"
                    height="32"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="#349875"
                    strokeWidth="2.2"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                  >
                    <path d="M5.5 12.5L10 17L18.5 7.5" />
                  </svg>
                </div>
              </div>
            </div>
          </section>

          <section className="workspace-surface px-6 py-3.5 mb-[16px]">
            <div className="flex items-center justify-between text-[13px] mb-2">
              <div className="flex items-center gap-2.5">
                <span className="text-[14.5px] font-semibold text-[#172334]">
                  {label(disk)}
                </span>
                <span className="text-[#657489] tabular-nums">
                  已使用 {percent(disk)}%
                </span>
              </div>
              <div className="flex items-center gap-3 tabular-nums">
                <span className="font-semibold text-[#172334]">
                  {fmt(disk.free)} 可用
                </span>
                <span className="text-[#657489]">总容量 {fmt(disk.total)}</span>
              </div>
            </div>
            <div className="w-full h-[7.5px] rounded-full bg-[#E8EDF4] overflow-hidden">
              <div
                className="h-full rounded-full"
                style={{
                  width: percent(disk) + "%",
                  background:
                    "linear-gradient(90deg, #E2A14F 0%, #D99037 100%)",
                }}
              ></div>
            </div>
          </section>

          <section className="workspace-surface overflow-hidden">
            <div className="px-6 h-[38px] border-b border-[#EDF1F5] flex items-center justify-between bg-[#F8FAFC]">
              <span className="text-[13px] font-semibold text-[#172334]">
                本次处理明细
              </span>
              <span className="text-[12.5px] text-[#657489] tabular-nums">
                共 {result.details.length} 项
              </span>
            </div>
            <div className="divide-y divide-[#F1F4F8] max-h-[245px] overflow-auto">
              {result.details.map((x) => (
                <div
                  key={x.name}
                  className="grid grid-cols-[200px_1fr_115px] items-center gap-4 px-6 h-[41px] text-sm"
                >
                  <span className="truncate">
                    {x.skipped ? "⚠" : "✓"} {x.name}
                  </span>
                  <span className="font-mono text-[#657489] text-xs truncate">
                    {chosen.find((c) => c.name === x.name)?.path}
                  </span>
                  <span className="text-right">{fmt(x.size)}</span>
                </div>
              ))}
            </div>
          </section>
        </div>

        <footer className="h-[56px] pt-3 border-t border-[#EDF1F5] flex items-center justify-between shrink-0">
          <span className="text-[13px] text-[#657489]">
            {result.warning || "已保存清理记录，并刷新磁盘容量。"}
          </span>
          <div className="flex items-center gap-3">
            <button type="button" className="btn-quiet" onClick={() => go(6)}>
              查看清理记录
            </button>
            <button type="button" className="btn-primary" onClick={() => go(1)}>
              返回存储概览
            </button>
          </div>
        </footer>
      </main>
    );
  return (
    <>
      {system ? (
        <main className="flex-1 bg-[#FAFBFD] px-9 pt-[22px] pb-[18px] flex flex-col min-w-0 min-h-0">
          <div className="flex items-center justify-between mb-[16px] h-[42px] shrink-0">
            <h1 className="text-[28px] leading-[36px] font-semibold tracking-[-0.02em] text-[#172334]">
              系统盘清理
            </h1>
            <button type="button" className="btn-quiet" onClick={reload}>
              <svg
                width="16"
                height="16"
                viewBox="0 0 24 24"
                fill="none"
                stroke="#526176"
                strokeWidth="1.75"
                strokeLinecap="round"
                strokeLinejoin="round"
              >
                <path d="M21 12A9 9 0 1 1 18.36 5.64" />
                <path d="M21 3V8.5H15.5" />
              </svg>
              <span>重新扫描</span>
            </button>
          </div>
          <section className="hero-surface h-[144px] px-7 py-4 flex items-center justify-between mb-[18px] shrink-0">
            <div className="w-[36%] flex flex-col justify-center">
              <div className="text-[13px] font-medium text-[#526176]">
                {label(disk)}
              </div>
              <div className="mt-1 flex items-baseline gap-1.5">
                <span className="text-[48px] leading-[1.02] font-semibold tracking-[-0.03em] text-[#172334] tabular-nums">
                  {parts(total)[0]}
                </span>
                <span className="text-[21px] leading-[1] font-medium text-[#526176]">
                  {parts(total)[1]}
                </span>
              </div>
              <div className="mt-1.5 text-[13px] text-[#657489]">
                预计可释放（含谨慎项目）
              </div>
            </div>
            <div className="h-[80px] w-[1px] bg-[#EDF1F5]"></div>
            <div className="w-[36%] pl-7 flex flex-col justify-center">
              <div className="text-[13px] font-medium text-[#657489]">
                已选择
              </div>
              <div className="mt-1 flex items-baseline gap-1.5">
                <span className="text-[28px] leading-[1.1] font-semibold tracking-[-0.02em] text-[#3478E5] tabular-nums">
                  {fmt(sum)}
                </span>
              </div>
              <div className="mt-1.5 flex items-center gap-1.5 text-[13px] font-medium text-[#287A5D]">
                <span className="w-[6px] h-[6px] rounded-full bg-[#349875]"></span>
                <span>{summary}</span>
              </div>
            </div>
            <div className="w-[24%] flex items-center justify-center pr-4">
              <div
                className="relative flex items-center justify-center"
                style={{ width: "116px", height: "116px" }}
              >
                <SmallGauge value={ratio} />
                <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none">
                  <div className="flex items-baseline gap-0.5">
                    <span className="text-[24px] leading-[1] font-semibold text-[#172334] tabular-nums">
                      {ratio}
                    </span>
                    <span className="text-[12px] font-medium text-[#526176]">
                      %
                    </span>
                  </div>
                  <span className="mt-1 text-[11px] text-[#657489]">
                    已选占比
                  </span>
                </div>
              </div>
            </div>
          </section>
          <section className="workspace-surface flex-1 min-h-0 grid grid-cols-[65%_35%] overflow-hidden mb-[16px]">
            <div className="flex flex-col min-h-0 border-r border-[#EDF1F5]">
              <div className="px-5 h-[44px] border-b border-[#EDF1F5] flex items-center justify-between shrink-0">
                <h2 className="text-[17px] font-semibold text-[#172334]">
                  扫描项目
                </h2>
                <button
                  type="button"
                  className="inline-flex items-center gap-1.5 text-[13px] font-medium text-[#3478E5] hover:text-[#2866CC] cursor-pointer"
                  onClick={safe}
                >
                  <svg
                    width="14"
                    height="14"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="1.9"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                  >
                    <path d="M12 3L5 6V11.5C5 16.2 8 20.2 12 21.5C16 20.2 19 16.2 19 11.5V6L12 3Z" />
                    <path d="M9 12L11 14L15 10" />
                  </svg>
                  <span>仅选安全项</span>
                </button>
              </div>
              <div className="grid grid-cols-[30px_1fr_102px_86px] items-center gap-2.5 px-5 h-[32px] border-b border-[#EDF1F5] text-[12.5px] font-medium text-[#657489] shrink-0 bg-[#F8FAFC]">
                <span></span>
                <span>项目名称</span>
                <span>清理等级</span>
                <span className="text-right">可释放</span>
              </div>
              <div className="flex-1 overflow-y-auto quiet-scroll">
                {items.map((item, k) => (
                  <div
                    key={k}
                    {...row(() => setFocus(k))}
                    className={
                      "clean-row " + (k === focus ? "is-selected" : "")
                    }
                  >
                    {item.level === 2 ? (
                      <div className="flex justify-center">
                        <div className="cb-box locked">
                          <svg
                            width="10"
                            height="10"
                            viewBox="0 0 24 24"
                            fill="none"
                            stroke="currentColor"
                            strokeWidth="2.1"
                            strokeLinecap="round"
                          >
                            <rect x="5" y="11" width="14" height="10" rx="2" />
                            <path d="M8 11V7a4 4 0 0 1 8 0v4" />
                          </svg>
                        </div>
                      </div>
                    ) : (
                      <button
                        aria-label={item.name}
                        aria-pressed={selected.includes(k)}
                        onClick={(e) => {
                          e.stopPropagation();
                          toggle(k);
                        }}
                      >
                        {selected.includes(k) ? (
                          <div className="flex justify-center">
                            <div className="cb-box checked">
                              <svg
                                width="10.5"
                                height="10.5"
                                viewBox="0 0 16 16"
                                fill="none"
                                stroke="#FFFFFF"
                                strokeWidth="2.3"
                                strokeLinecap="round"
                                strokeLinejoin="round"
                              >
                                <path d="M3.5 8.5L6.5 11.5L12.5 4.5" />
                              </svg>
                            </div>
                          </div>
                        ) : (
                          <div className="flex justify-center">
                            <div className="cb-box "></div>
                          </div>
                        )}
                      </button>
                    )}
                    <div className="text-[14px] truncate font-medium text-[#172334]">
                      {item.name}
                    </div>
                    {item.level === 0 ? (
                      <div className="flex items-center gap-1.5 text-[13px]">
                        <span className="w-[5.5px] h-[5.5px] rounded-full bg-[#349875]"></span>
                        <span className="text-[#287A5D]">安全清理</span>
                      </div>
                    ) : item.level === 1 ? (
                      <div className="flex items-center gap-1.5 text-[13px]">
                        <span className="w-[5.5px] h-[5.5px] rounded-full bg-[#D99037]"></span>
                        <span className="text-[#98601D]">谨慎清理</span>
                      </div>
                    ) : (
                      <div className="flex items-center gap-1.5 text-[13px] text-[#748297]">
                        <span>不可清理</span>
                      </div>
                    )}
                    <div className="text-right text-[13.5px] tabular-nums font-medium text-[#172334]">
                      {item.level === 2 ? "—" : fmt(item.size)}
                    </div>
                  </div>
                ))}
              </div>
            </div>
            <aside className="px-[22px] py-[18px] overflow-y-auto quiet-scroll bg-[#FFFFFF]">
              <div style={{ "--tone": tones[f.level] } as CSSProperties}>
                <div>
                  <div className="text-[12.5px] font-medium text-[#657489]">
                    项目预览
                  </div>
                  <h3 className="mt-1 text-[19px] leading-[25px] font-semibold text-[#172334]">
                    {f.name}
                  </h3>
                  <div className="mt-1">
                    <span className="inline-flex items-center gap-1.5 text-[13px] font-medium text-[var(--tone)]">
                      <span className="w-[5.5px] h-[5.5px] rounded-full bg-[var(--tone)]"></span>
                      {levels[f.level]} · {f.level === 2 ? "—" : fmt(f.size)}
                    </span>
                  </div>
                  <div className="mt-3.5">
                    <div className="text-[12px] font-medium text-[#657489]">
                      匹配位置
                    </div>
                    <div className="mt-0.5 text-[12.5px] leading-[18px] font-mono text-[#172334] break-all">
                      {f.path}
                    </div>
                  </div>
                  <div className="mt-3.5">
                    <div className="text-[12px] font-medium text-[#657489]">
                      匹配规则
                    </div>
                    <div className="mt-1 text-[13px] leading-[18px] text-[#526176]">
                      {f.rule}
                    </div>
                  </div>
                  <div className="mt-3.5 flex items-center justify-between py-2 border-y border-[#EDF1F5]">
                    <span className="text-[12.5px] text-[#657489]">
                      匹配文件
                    </span>
                    <span className="text-[13.5px] font-semibold text-[#172334] tabular-nums">
                      {f.count.toLocaleString()} 个
                    </span>
                  </div>
                  {f.samples.length > 0 ? (
                    <div className="mt-3">
                      <div className="text-[12px] font-medium text-[#657489] mb-1">
                        文件样本
                      </div>
                      {f.samples.slice(0, 3).map((s) => (
                        <div
                          key={s.path}
                          className="font-mono text-[12.5px] truncate text-[#526176]"
                        >
                          {s.name}
                        </div>
                      ))}
                      <button
                        onClick={() => modal("samples")}
                        type="button"
                        className="mt-2 inline-flex items-center gap-1 text-[13px] font-medium text-[#3478E5] hover:text-[#2866CC] cursor-pointer"
                      >
                        <span>查看文件样本</span>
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
                    </div>
                  ) : f.name === "回收站" && f.level === 1 ? (
                    <div className="mt-2 p-2 rounded-[9px] bg-[#FDF7EE] border border-[#F3DFC1] flex items-start gap-2">
                      <svg
                        className="w-3.5 h-3.5 text-[#D99037] shrink-0 mt-0.5"
                        viewBox="0 0 24 24"
                        fill="none"
                        stroke="currentColor"
                        strokeWidth="2"
                        strokeLinecap="round"
                      >
                        <circle cx="12" cy="12" r="9.5" />
                        <path d="M12 8V12.5" />
                        <circle
                          cx="12"
                          cy="16"
                          r="0.8"
                          fill="currentColor"
                          stroke="none"
                        />
                      </svg>
                      <div className="text-[12px] leading-[16px] text-[#98601D]">
                        清空后无法从回收站还原。清理前可在回收站中查看和还原文件。
                      </div>
                    </div>
                  ) : null}
                </div>
              </div>
            </aside>
          </section>
          <footer className="h-[56px] pt-3 border-t border-[#EDF1F5] flex items-center justify-between shrink-0">
            <div className="flex items-center gap-2.5">
              <span className="text-[14.5px] font-semibold text-[#172334] tabular-nums">
                已选 {selected.length} 项 · {fmt(sum)}
              </span>
              <span className="text-[#CBD5E1]">·</span>
              <span className="text-[13px] text-[#657489]">{hint}</span>
            </div>
            <button
              disabled={!selected.length}
              onClick={() => modal("confirm")}
              type="button"
              className="btn-primary"
            >
              <span>预览并清理</span>
              <svg
                width="15"
                height="15"
                viewBox="0 0 16 16"
                fill="none"
                stroke="currentColor"
                strokeWidth="1.75"
                strokeLinecap="round"
                strokeLinejoin="round"
              >
                <path d="M3.5 8H12.5M9 4.5L12.5 8L9 11.5" />
              </svg>
            </button>
          </footer>
        </main>
      ) : (
        <main className="flex-1 bg-[#FAFBFD] px-9 pt-[22px] pb-[18px] flex flex-col min-w-0 min-h-0">
          <div className="flex items-center justify-between mb-[16px] h-[42px] shrink-0">
            <h1 className="text-[28px] leading-[36px] font-semibold tracking-[-0.02em] text-[#172334]">
              其他磁盘清理
            </h1>
            <button type="button" className="btn-quiet" onClick={reload}>
              <svg
                width="16"
                height="16"
                viewBox="0 0 24 24"
                fill="none"
                stroke="#526176"
                strokeWidth="1.75"
                strokeLinecap="round"
                strokeLinejoin="round"
              >
                <path d="M21 12A9 9 0 1 1 18.36 5.64" />
                <path d="M21 3V8.5H15.5" />
              </svg>
              <span>重新扫描</span>
            </button>
          </div>
          <section className="hero-surface h-[144px] px-7 py-4 flex items-center justify-between mb-[18px] shrink-0 relative z-20">
            <div className="w-[36%] flex flex-col justify-center">
              <div className="relative inline-block">
                <div className="relative">
                  <button
                    type="button"
                    className="h-[32px] px-2 -ml-2 rounded-[9px] inline-flex items-center gap-2 text-[15px] font-semibold text-[#172334] hover:bg-[#F4F7FB] cursor-pointer"
                  >
                    <svg
                      width="22"
                      height="22"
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
                        strokeWidth="1.3"
                      />{" "}
                      <path
                        d="M3.5 22H30.5"
                        stroke="#E4EAF2"
                        strokeWidth="1.2"
                      />{" "}
                      <rect
                        x="9"
                        y="13.2"
                        width="14"
                        height="2.4"
                        rx="1.2"
                        fill="#9AA7B8"
                        fillOpacity="0.55"
                      />{" "}
                      <circle cx="25.5" cy="25" r="1.4" fill="#349875" />{" "}
                    </svg>
                    <span className="truncate max-w-[170px]">
                      {label(disk)}
                    </span>
                    <svg
                      width="14"
                      height="14"
                      viewBox="0 0 16 16"
                      fill="none"
                      stroke="#657489"
                      strokeWidth="1.6"
                      strokeLinecap="round"
                      strokeLinejoin="round"
                    >
                      <path d="M4 6L8 10L12 6" />
                    </svg>
                  </button>
                  <Picker {...{ disks, disk, switchDisk }} />
                </div>
              </div>
              <div className="mt-1 flex items-baseline gap-1.5">
                <span className="text-[48px] leading-[1.02] font-semibold tracking-[-0.03em] text-[#172334] tabular-nums">
                  {parts(total)[0]}
                </span>
                <span className="text-[21px] leading-[1] font-medium text-[#526176]">
                  {parts(total)[1]}
                </span>
              </div>
              <div className="mt-1.5 text-[13px] text-[#657489]">
                预计可释放
              </div>
            </div>
            <div className="h-[80px] w-[1px] bg-[#EDF1F5]"></div>
            <div className="w-[36%] pl-7 flex flex-col justify-center">
              <div className="text-[13px] font-medium text-[#657489]">
                已选择
              </div>
              <div className="mt-1 flex items-baseline gap-1.5">
                <span className="text-[28px] leading-[1.1] font-semibold tracking-[-0.02em] text-[#526176] tabular-nums">
                  {fmt(sum)}
                </span>
              </div>
              <div className="mt-1.5 flex items-center gap-1.5 text-[13px] font-medium text-[#657489]">
                <span className="w-[6px] h-[6px] rounded-full bg-[#94A3B8]"></span>
                <span>{summary}</span>
              </div>
            </div>
            <div className="w-[24%] flex items-center justify-center pr-4">
              <div
                className="relative flex items-center justify-center"
                style={{ width: "116px", height: "116px" }}
              >
                <SmallGauge value={ratio} />
                <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none">
                  <div className="flex items-baseline gap-0.5">
                    <span className="text-[24px] leading-[1] font-semibold text-[#172334] tabular-nums">
                      {ratio}
                    </span>
                    <span className="text-[12px] font-medium text-[#526176]">
                      %
                    </span>
                  </div>
                  <span className="mt-1 text-[11px] text-[#657489]">
                    已选占比
                  </span>
                </div>
              </div>
            </div>
          </section>
          <section className="workspace-surface flex-1 min-h-0 grid grid-cols-[65%_35%] overflow-hidden mb-[16px]">
            <div className="flex flex-col min-h-0 border-r border-[#EDF1F5] justify-between">
              <div className="flex flex-col min-h-0">
                <div className="px-5 h-[44px] border-b border-[#EDF1F5] flex items-center justify-between shrink-0">
                  <h2 className="text-[17px] font-semibold text-[#172334]">
                    扫描项目
                  </h2>
                  <span className="text-[13px] text-[#657489] tabular-nums">
                    {items.length + " 个项目"}
                  </span>
                </div>
                <div className="grid grid-cols-[30px_1fr_102px_86px] items-center gap-2.5 px-5 h-[32px] border-b border-[#EDF1F5] text-[12.5px] font-medium text-[#657489] shrink-0 bg-[#F8FAFC]">
                  <span></span>
                  <span>项目名称</span>
                  <span>清理等级</span>
                  <span className="text-right">可释放</span>
                </div>
                <div>
                  {items.map((item, k) => (
                    <div
                      key={k}
                      {...row(() => setFocus(k))}
                      className={
                        "drive-row " + (k === focus ? "is-selected" : "")
                      }
                    >
                      {item.level === 2 ? (
                        <div className="flex justify-center">
                          <div className="cb-box locked">
                            <svg
                              width="10"
                              height="10"
                              viewBox="0 0 24 24"
                              fill="none"
                              stroke="currentColor"
                              strokeWidth="2.1"
                              strokeLinecap="round"
                            >
                              <rect
                                x="5"
                                y="11"
                                width="14"
                                height="10"
                                rx="2"
                              />
                              <path d="M8 11V7a4 4 0 0 1 8 0v4" />
                            </svg>
                          </div>
                        </div>
                      ) : (
                        <button
                          aria-label={item.name}
                          aria-pressed={selected.includes(k)}
                          onClick={(e) => {
                            e.stopPropagation();
                            toggle(k);
                          }}
                        >
                          {selected.includes(k) ? (
                            <div className="flex justify-center">
                              <div className="cb-box checked">
                                <svg
                                  width="10.5"
                                  height="10.5"
                                  viewBox="0 0 16 16"
                                  fill="none"
                                  stroke="#FFFFFF"
                                  strokeWidth="2.3"
                                  strokeLinecap="round"
                                  strokeLinejoin="round"
                                >
                                  <path d="M3.5 8.5L6.5 11.5L12.5 4.5" />
                                </svg>
                              </div>
                            </div>
                          ) : (
                            <div className="flex justify-center">
                              <div className="cb-box "></div>
                            </div>
                          )}
                        </button>
                      )}
                      <div className="min-w-0">
                        <div className="text-[14.5px] leading-[20px] truncate font-medium text-[#172334]">
                          {item.name}
                        </div>
                        <div className="text-[12.5px] leading-[17px] font-mono text-[#657489] truncate mt-0.5">
                          {item.path}
                        </div>
                      </div>
                      {item.level === 0 ? (
                        <div className="flex items-center gap-1.5 text-[13px]">
                          <span className="w-[5.5px] h-[5.5px] rounded-full bg-[#349875]"></span>
                          <span className="text-[#287A5D]">安全清理</span>
                        </div>
                      ) : item.level === 1 ? (
                        <div className="flex items-center gap-1.5 text-[13px]">
                          <span className="w-[5.5px] h-[5.5px] rounded-full bg-[#D99037]"></span>
                          <span className="text-[#98601D]">谨慎清理</span>
                        </div>
                      ) : (
                        <div className="flex items-center gap-1.5 text-[13px] text-[#748297]">
                          <span>不可清理</span>
                        </div>
                      )}
                      <div className="text-right text-[13.5px] tabular-nums font-medium text-[#172334]">
                        {item.level === 2 ? "—" : fmt(item.size)}
                      </div>
                    </div>
                  ))}
                </div>
              </div>
              <div className="px-5 py-3 border-t border-[#EDF1F5] bg-[#FAFBFD]/70 flex items-start gap-2.5">
                <svg
                  width="15"
                  height="15"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="#657489"
                  strokeWidth="1.85"
                  className="shrink-0 mt-0.5"
                >
                  <circle cx="12" cy="12" r="9.5" />
                  <path d="M12 8v5" />
                  <circle
                    cx="12"
                    cy="16.5"
                    r="0.9"
                    fill="#657489"
                    stroke="none"
                  />
                </svg>
                <div className="text-[12.5px] leading-[18px] text-[#657489]">
                  <span className="font-medium text-[#526176]">清理范围：</span>
                  仅检查当前磁盘的回收站与根目录下的 Temp、Tmp
                  文件夹。其他位置不会纳入本次扫描。
                </div>
              </div>
            </div>
            <aside className="px-[22px] py-[15px] overflow-y-auto quiet-scroll bg-[#FFFFFF]">
              <div style={{ "--tone": tones[f.level] } as CSSProperties}>
                <div>
                  <div className="text-[12.5px] font-medium text-[#657489]">
                    项目预览
                  </div>
                  <h3 className="mt-1 text-[19px] leading-[25px] font-semibold text-[#172334]">
                    {f.name}
                  </h3>
                  <div className="mt-1">
                    <span className="inline-flex items-center gap-1.5 text-[13px] font-medium text-[var(--tone)]">
                      <span className="w-[5.5px] h-[5.5px] rounded-full bg-[var(--tone)]"></span>
                      {levels[f.level]} · {f.level === 2 ? "—" : fmt(f.size)}
                    </span>
                  </div>
                  <div className="mt-3.5">
                    <div className="text-[12px] font-medium text-[#657489]">
                      匹配位置
                    </div>
                    <div className="mt-0.5 text-[12.5px] leading-[18px] font-mono text-[#172334] break-all">
                      {f.path}
                    </div>
                  </div>
                  <div className="mt-3.5">
                    <div className="text-[12px] font-medium text-[#657489]">
                      匹配规则
                    </div>
                    <div className="mt-1 text-[13px] leading-[18px] text-[#526176]">
                      {f.rule}
                    </div>
                  </div>
                  <div className="mt-3.5 flex items-center justify-between py-2 border-y border-[#EDF1F5]">
                    <span className="text-[12.5px] text-[#657489]">
                      匹配文件
                    </span>
                    <span className="text-[13.5px] font-semibold text-[#172334] tabular-nums">
                      {f.count.toLocaleString()} 个
                    </span>
                  </div>
                  {f.samples.length > 0 ? (
                    <div className="mt-3">
                      <div className="text-[12px] font-medium text-[#657489] mb-1">
                        文件样本
                      </div>
                      {f.samples.slice(0, 3).map((s) => (
                        <div
                          key={s.path}
                          className="font-mono text-[12.5px] truncate text-[#526176]"
                        >
                          {s.name}
                        </div>
                      ))}
                      <button
                        onClick={() => modal("samples")}
                        type="button"
                        className="mt-2 inline-flex items-center gap-1 text-[13px] font-medium text-[#3478E5] hover:text-[#2866CC] cursor-pointer"
                      >
                        <span>查看文件样本</span>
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
                    </div>
                  ) : f.name === "回收站" && f.level === 1 ? (
                    <div className="mt-2 p-2 rounded-[9px] bg-[#FDF7EE] border border-[#F3DFC1] flex items-start gap-2">
                      <svg
                        className="w-3.5 h-3.5 text-[#D99037] shrink-0 mt-0.5"
                        viewBox="0 0 24 24"
                        fill="none"
                        stroke="currentColor"
                        strokeWidth="2"
                        strokeLinecap="round"
                      >
                        <circle cx="12" cy="12" r="9.5" />
                        <path d="M12 8V12.5" />
                        <circle
                          cx="12"
                          cy="16"
                          r="0.8"
                          fill="currentColor"
                          stroke="none"
                        />
                      </svg>
                      <div className="text-[12px] leading-[16px] text-[#98601D]">
                        清空后无法从回收站还原。清理前可在回收站中查看和还原文件。
                      </div>
                    </div>
                  ) : null}
                </div>
              </div>
            </aside>
          </section>
          <footer className="h-[56px] pt-3 border-t border-[#EDF1F5] flex items-center justify-between shrink-0">
            <div className="flex items-center gap-2.5">
              <span className="text-[14.5px] font-semibold text-[#526176] tabular-nums">
                已选 {selected.length} 项 · {fmt(sum)}
              </span>
              <span className="text-[#CBD5E1]">·</span>
              <span className="text-[13px] text-[#657489]">{hint}</span>
            </div>
            <button
              disabled={!selected.length}
              onClick={() => modal("confirm")}
              type="button"
              className="btn-primary"
            >
              <span>预览并清理</span>
              <svg
                width="15"
                height="15"
                viewBox="0 0 16 16"
                fill="none"
                stroke="currentColor"
                strokeWidth="1.75"
                strokeLinecap="round"
                strokeLinejoin="round"
              >
                <path d="M3.5 8H12.5M9 4.5L12.5 8L9 11.5" />
              </svg>
            </button>
          </footer>
        </main>
      )}
      {panel === "samples" && (
        <Dialog title={f.name} close={close}>
          <p>只读预览 · 最多展示 30 个文件</p>
          {f.samples.map((s) => (
            <p key={s.path}>
              {s.path}
              <br />
              {s.time} · {fmt(s.size)}
            </p>
          ))}
        </Dialog>
      )}
      {panel === "confirm" && (
        <Dialog
          title="清理前，再确认一下"
          close={close}
          ok="确认清理"
          submit={run}
        >
          <div className="pb-4 border-b text-sm text-[#526176]">
            <b className="text-[42px] font-semibold text-[#172334]">
              {parts(sum)[0]}
            </b>{" "}
            {parts(sum)[1]}
            <br />
            预计释放 · {chosen.length} 个项目 · {label(disk)}
          </div>
          {chosen.map((x) => (
            <div className="pair" key={x.name}>
              <span>
                {x.name} · {levels[x.level]}
              </span>
              {fmt(x.size)}
            </div>
          ))}
          <p className="warn">
            所选文件将永久删除，无法撤销。
            {chosen.some((x) => x.name === "回收站") &&
              "将清空该盘整个回收站，包括清理前新放入的文件。"}
          </p>
        </Dialog>
      )}
      {panel === "busy" && (
        <div className="busy fixed inset-0 z-50 bg-[#17233433] flex items-center justify-center">
          <div className="w-[370px] rounded-[18px] bg-white shadow-xl py-8 text-center">
            <div className="wait mx-auto mb-4" />
            <h2 className="text-lg font-semibold">正在清理</h2>
            <p className="text-sm my-2">正在处理 {chosen.length} 个清理项目…</p>
            预计释放 {fmt(sum)}
          </div>
        </div>
      )}
    </>
  );
}
