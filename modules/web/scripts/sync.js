import { URL } from "node:url";
import fs from "node:fs";
import process from "node:process";

if (!process.env.GITHUB_ENV && !process.env.SYNC_ASSETS) {
  console.log("非 CI 或 SYNC_ASSETS 环境，取消文件复制");
  process.exit();
}
const FUNREAD_ASSETS_WEB_VUE_DIR = new URL(
  "../../../app/src/main/assets/web/vue",
  import.meta.url,
);
const VUE_DIST_DIR = new URL("../dist", import.meta.url);

console.log("> delete", FUNREAD_ASSETS_WEB_VUE_DIR.pathname);
// 删除
fs.rm(
  FUNREAD_ASSETS_WEB_VUE_DIR,
  {
    force: true,
    recursive: true,
  },
  (error) => {
    if (error) console.log(error);
    console.log("> mkdir", FUNREAD_ASSETS_WEB_VUE_DIR.pathname);
    fs.mkdir(FUNREAD_ASSETS_WEB_VUE_DIR, (error) => {
      if (error) return console.error(error);
      console.log("> cp dist files");
      fs.cp(
        VUE_DIST_DIR,
        FUNREAD_ASSETS_WEB_VUE_DIR,
        {
          recursive: true,
        },
        (error) => {
          if (error) {
            console.warn("> cp error, you may copy files yourshelf");
            throw error;
          }
          console.log("> cp success");
        },
      );
    });
  },
);
