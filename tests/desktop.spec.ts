import { test, expect } from "@playwright/test";
test("六页与关键操作", async ({ page }, info) => {
  const errors: string[] = [];
  page.on("pageerror", (e) => errors.push(e.message));
  await page.addInitScript(() => {
    const mb = 1024 ** 2,
      gb = mb * 1024;
    const sys = "C:\\",
      other = "D:\\";
    const disks = [
      { path: sys, system: true, total: 256 * gb, free: 42 * gb },
      { path: other, system: false, total: 512 * gb, free: 320 * gb },
    ];
    const items =
      "当前用户临时文件,Windows 临时文件,缩略图缓存,Edge 浏览器缓存,Chrome 浏览器缓存,回收站,Windows 更新下载缓存,系统卷信息,Windows 组件存储"
        .split(",")
        .map((name, i) => ({
          name,
          level: i < 5 ? 0 : i < 7 ? 1 : 2,
          path:
            i === 5
              ? "C:\\$RECYCLE.BIN"
              : "C:\\Users\\Alex\\AppData\\Local\\Temp",
          rule: "仅处理上次修改时间超过 2 天的文件。",
          size: [512, 256, 128, 384, 256, 512, 1024, 0, 0][i] * mb,
          count: 1248,
          samples: ["setup_2026.tmp", "cache_07.tmp", "session_data.tmp"].map(
            (name) => ({ name, path: "C:\\Temp\\" + name, size: 1024 }),
          ),
        }));
    const apps = [
      "7-Zip",
      "Adobe Acrobat",
      "Blender",
      "Discord",
      "Firefox",
      "Google Chrome",
      "Microsoft Edge",
      "Microsoft Visual Studio Code",
      "Notion",
      "Spotify",
      "VLC media player",
    ].map((name, i) => ({
      name,
      vendor: [
        "Igor Pavlov",
        "Adobe Inc.",
        "Blender Foundation",
        "Discord Inc.",
        "Mozilla",
        "Google LLC",
        "Microsoft Corporation",
        "Microsoft Corporation",
        "Notion Labs, Inc.",
        "Spotify AB",
        "VideoLAN",
      ][i],
      path: "C:\\Users\\Alex\\AppData\\Local\\Programs\\Microsoft VS Code",
      version: "1.96.2",
      date: "2026-10-18",
      scope: "当前用户",
      size: [5.8, 1454, 1393, 368, 284, 632, 524, 428, 486, 312, 176][i] * mb,
    }));
    const tree =
      "Projects,Games,Media,Downloads,Applications,Documents,Backups,Archive,其他"
        .split(",")
        .map((name, i) => ({
          name,
          size: [48, 42, 32, 24, 18, 12, 8, 5, 3][i] * gb,
          dir: true,
          path: other + name,
          time: "2026-12-06 14:32",
        }));
    const logs = Array.from({ length: 6 }, (_, i) => ({
      name: i % 2 ? "其他磁盘清理" : "系统盘清理",
      time: "今天 14:32",
      path: i % 2 ? other : sys,
      size: 1.28 * gb,
      details: items.slice(0, 5),
      skipped: i === 3 ? 1 : 0,
    }));
    Object.assign(window, {
      __TAURI_INTERNALS__: {
        invoke: async (cmd: string, args: any) => {
          switch (cmd) {
            case "drives":
              return disks;
            case "scan":
              return {
                id: 3,
                items:
                  args.path === sys
                    ? items
                    : [
                        "回收站",
                        "磁盘临时目录 Temp",
                        "磁盘临时目录 Tmp",
                        "系统卷信息",
                      ].map((name, i) => ({
                        ...items[5],
                        name,
                        path:
                          other +
                          [
                            "$RECYCLE.BIN",
                            "Temp",
                            "Tmp",
                            "System Volume Information",
                          ][i],
                        size: [512, 1024, 512, 0][i] * mb,
                        level: i === 3 ? 2 : 1,
                        count: 32,
                        samples: [],
                        rule: "清空当前磁盘回收站。",
                      })),
              };
            case "installed":
              return apps;
            case "history":
              return logs;
            case "analyze":
              return {
                items: tree,
                large: tree.slice(0, 2),
                size: 192 * gb,
                skipped: 0,
              };
            case "clean":
              return logs[3];
            case "cancel":
              return;
            default:
              throw Error(cmd);
          }
        },
      },
    });
  });
  await page.goto("/");
  const tab = (n: number) =>
    page
      .locator("nav button")
      .nth(n - 1)
      .click();
  for (let i = 1; i <= 6; i++) {
    if (i !== 1) await tab(i);
    await expect(page.locator("h1")).toBeVisible({ timeout: 5000 });
    if (i === 4) await page.locator(".app-row").nth(7).click();
    await page.mouse.move(1, 1);
    await page.evaluate(() => document.fonts.ready);
    await page.screenshot({ path: info.outputPath(i + ".png") });
    if (i === 2) {
      await page.getByText("查看文件样本").click();
      await page.keyboard.press("Escape");
      await page.getByRole("button", { name: "预览并清理" }).click();
      await page.getByText("取消", { exact: true }).click();
    }
    if (i === 3) {
      const action = page.getByRole("button", { name: "预览并清理" });
      await expect(action).toBeDisabled();
      await page.locator("button[aria-pressed]").first().click();
      await action.click();
      await page.getByText("确认清理", { exact: true }).click();
      await expect(page.locator("h1")).toContainText("部分未处理");
      await page.keyboard.press("Escape");
    }
    if (i === 4) {
      await page.locator("input").fill("Discord");
      await expect(page.locator(".app-row")).toHaveCount(1);
    }
    if (i === 5) {
      await page.getByText("大文件", { exact: true }).click();
      await expect(page.locator(".pair")).toHaveCount(2);
    }
  }
  await page.locator("select").last().selectOption({ label: "部分未处理" });
  await expect(page.locator(".hist-row")).toHaveCount(1);
  expect(errors).toEqual([]);
});
