import { useState } from "react";

import { Log, Action, parts, fmt, row, Empty } from "./shared";
const operations = ["全部操作", "系统盘清理", "其他磁盘清理", "卸载残留"],
  statuses = ["全部结果", "已完成", "部分未处理"];
function Filter({
  values,
  value,
  set,
}: {
  values: string[];
  value: string;
  set: (s: string) => void;
}) {
  return (
    <select
      aria-label={values[0]}
      className="quiet-select"
      value={value}
      onChange={(e) => set(e.target.value)}
    >
      {values.map((x) => (
        <option key={x}>{x}</option>
      ))}
    </select>
  );
}
export function History({ logs, refresh }: { logs: Log[]; refresh: Action }) {
  const [query, search] = useState(""),
    [status, setStatus] = useState(statuses[0]),
    [op, setOp] = useState(operations[0]),
    [current, choose] = useState<Log>();
  const last = logs[0],
    sum = logs.reduce((a, x) => a + x.size, 0),
    list = logs.filter(
      (x) =>
        (op === operations[0] || x.name === op) &&
        (status === statuses[0] || status === statuses[x.skipped ? 2 : 1]) &&
        (x.name + x.path).toLowerCase().includes(query.toLowerCase()),
    );
  const f = current && list.includes(current) ? current : list[0];
  return (
    <main className="flex-1 min-w-0 bg-[#FAFBFD] px-[36px] pt-[22px] pb-[16px] flex flex-col">
      <div className="flex items-center justify-between h-[40px] shrink-0">
        <h1 className="text-[28px] leading-[36px] font-semibold tracking-[-0.02em] text-[#172334]">
          清理记录
        </h1>
        <div className="flex items-center gap-3.5">
          <div className="inline-flex items-center gap-1.5 text-[13px] text-[#657489]">
            <svg
              width="13.5"
              height="13.5"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="1.8"
              strokeLinecap="round"
            >
              <rect x="5" y="11" width="14" height="10" rx="2" />
              <path d="M8 11V7a4 4 0 0 1 8 0v4" />
            </svg>
            <span>仅保存在本机</span>
          </div>
          <button type="button" className="btn-quiet" onClick={refresh}>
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
            <span>刷新</span>
          </button>
        </div>
      </div>
      <section className="mt-3.5 hero-surface h-[112px] px-7 grid grid-cols-[1.2fr_0.9fr_1fr] items-center shrink-0">
        <div className="pr-6">
          <div className="text-[12.5px] font-medium text-[#657489]">
            累计释放空间
          </div>
          <div className="mt-1 flex items-baseline gap-1.5 tabular-nums">
            <span className="text-[40px] leading-[44px] font-semibold tracking-[-0.025em] text-[#172334]">
              {parts(sum)[0]}
            </span>
            <span className="text-[17px] font-medium text-[#526176]">
              {parts(sum)[1]}
            </span>
          </div>
        </div>
        <div className="px-6 border-l border-[#EDF1F5]">
          <div className="text-[12.5px] font-medium text-[#657489]">
            记录操作
          </div>
          <div className="mt-1 flex items-baseline gap-1.5 tabular-nums">
            <span className="text-[28px] leading-[34px] font-semibold text-[#172334]">
              {logs.length}
            </span>
            <span className="text-[14.5px] font-medium text-[#526176]">次</span>
          </div>
        </div>
        <div className="pl-6 border-l border-[#EDF1F5]">
          <div className="text-[12.5px] font-medium text-[#657489]">
            最近一次清理
          </div>
          <div className="mt-1 flex items-baseline gap-2.5 tabular-nums">
            <span className="text-[28px] leading-[34px] font-semibold text-[#172334]">
              {parts(last?.size ?? 0)[0]}{" "}
              <span className="text-[14.5px] font-medium text-[#526176]">
                {parts(last?.size ?? 0)[1]}
              </span>
            </span>
            <span className="text-[12.5px] text-[#657489]">
              {last?.time ?? "暂无"}
            </span>
          </div>
        </div>
      </section>
      <div className="mt-3 h-[38px] flex items-center justify-between gap-3 shrink-0">
        <div className="relative w-[320px]">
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
            placeholder="搜索操作或处理路径"
          />
        </div>
        <div className="flex items-center gap-2.5">
          <Filter values={operations} value={op} set={setOp} />
          <Filter values={statuses} value={status} set={setStatus} />
        </div>
      </div>
      <section className="mt-3 workspace-surface flex-1 min-h-0 grid grid-cols-[66fr_34fr] overflow-hidden">
        <div className="border-r border-[#EDF1F5] flex flex-col min-h-0">
          <div className="px-5 h-[42px] flex items-center justify-between border-b border-[#EDF1F5] shrink-0">
            <span className="text-[15px] font-semibold text-[#172334]">
              最近操作
            </span>
            <span className="text-[12.5px] text-[#748297]">按时间倒序</span>
          </div>
          <div className="flex-1 overflow-y-auto quiet-scroll">
            {list.map((a, k) => (
              <div
                key={k}
                {...row(() => choose(a))}
                className={"hist-row " + (f === a ? "is-selected" : "")}
              >
                <div className="flex items-center justify-between gap-2">
                  <div className="flex items-center gap-2.5 min-w-0">
                    <span className="text-[12.5px] text-[#657489] tabular-nums shrink-0">
                      {a.time}
                    </span>
                    <span className="text-[14.5px] font-medium text-[#172334] truncate">
                      {a.name}
                    </span>
                  </div>
                  <div className="flex items-center gap-4 shrink-0">
                    <span className="text-[13.5px] font-semibold text-[#172334] tabular-nums">
                      {"约 " + fmt(a.size)}
                    </span>
                    {a.skipped ? (
                      <div className="w-[84px] flex justify-end">
                        <span className="inline-flex items-center gap-1.5 text-[12.5px] font-medium text-[#98601D]">
                          <svg
                            width="13"
                            height="13"
                            viewBox="0 0 24 24"
                            fill="none"
                            stroke="#D99037"
                            strokeWidth="2"
                            strokeLinecap="round"
                          >
                            <circle cx="12" cy="12" r="9.5" />
                            <path d="M12 8V12.5" />
                            <circle
                              cx="12"
                              cy="16"
                              r="0.8"
                              fill="#D99037"
                              stroke="none"
                            />
                          </svg>
                          部分未处理
                        </span>
                      </div>
                    ) : (
                      <div className="w-[84px] flex justify-end">
                        <span className="inline-flex items-center gap-1.5 text-[12.5px] font-medium text-[#287A5D]">
                          <span className="w-[6px] h-[6px] rounded-full bg-[#349875]"></span>
                          已完成
                        </span>
                      </div>
                    )}
                  </div>
                </div>
                <div className="mt-0.5 flex items-center gap-2 text-[12.5px] text-[#657489]">
                  <span className="font-mono truncate">{a.path}</span>
                  <span className="text-[#CBD5E1]">·</span>
                  <span className="shrink-0 tabular-nums">
                    {a.details.length + " 个项目"}
                  </span>
                </div>
              </div>
            ))}
            {!list.length && <Empty />}
          </div>
        </div>
        {f && (
          <aside className="px-[22px] py-[16px] flex flex-col min-h-0 bg-[#FFFFFF]">
            <div className="text-[12.5px] font-medium text-[#657489]">
              处理详情
            </div>
            <div className="mt-1.5 flex items-baseline justify-between gap-2">
              <h3 className="text-[17.5px] leading-[23px] font-semibold text-[#172334]">
                {f.name}
              </h3>
              <span className="inline-flex items-center gap-1 text-[12.5px] font-medium text-[#287A5D]">
                <svg
                  width="13"
                  height="13"
                  viewBox="0 0 16 16"
                  fill="none"
                  stroke="#349875"
                  strokeWidth="2"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                >
                  <path d="M3.5 8.5L6.5 11.5L12.5 4.5" />
                </svg>
                {f.skipped ? "部分未处理" : "已完成"}
              </span>
            </div>
            <div className="mt-1 text-[22px] leading-[28px] font-semibold text-[#172334] tabular-nums">
              {"约 " + fmt(f.size)}
            </div>
            <div className="mt-3 pt-2.5 border-t border-[#EDF1F5] grid grid-cols-2 gap-y-2 gap-x-4 text-[12.5px]">
              <div>
                <span className="text-[#657489]">完成时间：</span>
                <span className="font-medium text-[#172334] tabular-nums">
                  {f.time}
                </span>
              </div>
              <div>
                <span className="text-[#657489]">处理位置：</span>
                <span className="font-mono text-[#172334]">{f.path}</span>
              </div>
              <div>
                <span className="text-[#657489]">处理项目：</span>
                <span className="font-medium text-[#172334] tabular-nums">
                  {f.details.length} 项
                </span>
              </div>
              <div>
                <span className="text-[#657489]">跳过或失败：</span>
                <span className="font-medium text-[#172334] tabular-nums">
                  {f.skipped} 项
                </span>
              </div>
            </div>
            <div className="mt-3.5 pt-2.5 border-t border-[#EDF1F5] flex-1 min-h-0 flex flex-col">
              <div className="text-[12px] font-medium text-[#657489] mb-1 shrink-0">
                处理明细
              </div>
              <div className="flex-1 overflow-y-auto quiet-scroll">
                {f.details.map((item, k) => (
                  <div
                    key={k}
                    className="flex items-center justify-between py-1.5 text-[13px] border-b border-[#F1F4F8] last:border-b-0"
                  >
                    <span className="text-[#526176] truncate pr-2">
                      {item.name}
                    </span>
                    <span className="font-medium text-[#172334] tabular-nums shrink-0">
                      {fmt(item.size)}
                    </span>
                  </div>
                ))}
              </div>
            </div>
          </aside>
        )}
      </section>
      <footer className="h-[52px] pt-2.5 border-t border-[#EDF1F5] flex items-center justify-between shrink-0">
        <div className="flex items-center gap-2 text-[13px] text-[#657489] tabular-nums">
          <span className="font-medium text-[#172334]">
            共 {list.length} 条记录
          </span>
          <span className="text-[#CBD5E1]">·</span>
          <span>最多显示最近 200 条记录</span>
        </div>
      </footer>
    </main>
  );
}
