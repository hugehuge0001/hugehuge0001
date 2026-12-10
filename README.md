# 免费视频转码流水线

基于 GitHub Actions + FFmpeg 的零成本视频转码流水线。公开仓库的标准 runner **无限免费分钟**，私有仓库每月 2000 分钟免费额度，个人转码完全够用。

## 能力

- 5 种预设：网页 H.264 / H.265 / 720p 极限压缩 / 提取 MP3 / 截取封面
- 两种触发：推送视频到 `input/` 自动转码，或在 Actions 页面手动触发并填 URL
- 产物通过 Artifact 下载（保留 7 天），不污染仓库体积
- 批量处理：一次放入多个视频，逐个转码

## 一、部署（真实可执行命令）

本项目已部署在公开仓库 `hugehuge0001/hugehuge0001`，仓库地址：`https://github.com/hugehuge0001/hugehuge0001`。以下是从零重建的命令（供参考）。

### 方式 A：已安装 gh CLI（本机已装 v2.106）

```bash
# 1. 确认已登录
gh auth status

# 2. 创建公开仓库（无限免费分钟）
gh repo create free-video-transcode --public --description "免费视频转码流水线" --confirm

# 3. 进入项目目录并推送
cd free-video-transcode
git init -b main
git remote add origin https://github.com/hugehuge0001/free-video-transcode.git
git add . && git commit -m "init: 视频转码流水线"
git push -u origin main
```

### 方式 B：纯网页操作（无需命令行）

1. 打开 https://github.com/new
2. Repository name 填 `free-video-transcode`，选 **Public**，勾选 Add a README
3. 创建后，把本项目的 `.github/`、`scripts/`、`input/`、`output/`、`.gitignore` 上传到仓库根目录
4. 确认 `.github/workflows/transcode.yml` 路径正确

## 二、使用

### 触发方式 1：推送视频（适合本地文件）

```bash
# 把视频放进 input/，push 后自动触发转码
cp /path/to/your/video.mp4 input/
git add input/ && git commit -m "add video" && git push
```

在 Actions 页面可看到实时进度。

### 触发方式 2：手动填 URL（适合网盘/直链视频，不占仓库空间）

1. 进入仓库 **Actions** 标签 → 左侧选 **视频转码流水线** → **Run workflow**
2. 参数：
   - `preset`：选预设（默认 web-h264）
   - `crf`：质量 18-28（默认 23，越小越清晰体积越大）
   - `single_url`：视频直链 URL，填写后只转这一个

命令行等价写法：

```bash
gh workflow run transcode.yml \
  -f preset=web-h264 \
  -f crf=23 \
  -f single_url="https://example.com/video.mp4"
```

### 下载产物

```bash
# 列出最近的 run
gh run list --workflow transcode.yml

# 下载指定 run 的转码产物（把 ID 换成实际值）
gh run download <RUN_ID>
```

也可在 Actions 页面点进对应 run，底部 Artifacts 区域点击下载。

## 三、预设说明

| 预设 | 说明 | 输出 | 适用场景 |
|------|------|------|----------|
| `web-h264` | H.264 + AAC，faststart | `*_h264.mp4` | 网页、微信、绝大多数设备（推荐） |
| `web-h265` | H.265/HEVC，同画质更小 | `*_h265.mp4` | 节省空间、新设备 |
| `compress-720p` | 缩放 720p + CRF 28 | `*_720p.mp4` | 分享、存档、体积优先 |
| `audio-mp3` | 仅提取音频 | `*.mp3` | 播客、音频素材 |
| `thumbnail` | 截取第 3 秒封面 | `*_cover.jpg` | 封面图 |

## 四、免费额度与注意事项

- **公开仓库**：标准 Linux runner 完全免费、不限分钟；单 job 最长 6 小时。
- **私有仓库**：每月约 2000 分钟（$12 额度），Linux 2 核每 0.006 美元/分钟。
- **Artifact 存储**：免费账户 500 MB；产物只保留 7 天，请及时下载。
- **磁盘**：runner 约 14 GB 可用空间，超大文件请用 `compress-720p` 预设。
- **macOS runner** 按 10 倍速率扣费，本流水线固定用 `ubuntu-latest`，不消耗额度和金钱。
- FFmpeg 编码器（libx264/libx265/libmp3lame）在 workflow 中会自动检测，缺失则自动安装。

## 五、目录结构

```
.
├── .github/workflows/transcode.yml   # 流水线定义
├── scripts/transcode.sh              # 转码核心脚本
├── input/                            # 放入待转码视频（不入库）
├── output/                           # 转码产物（通过 Artifact 下载）
└── .gitignore
```
