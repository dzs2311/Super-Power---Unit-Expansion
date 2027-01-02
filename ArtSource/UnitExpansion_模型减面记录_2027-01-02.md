# 文明5 单位扩展模组 · 模型减面记录

**记录日期：** 2027-01-02　　**阶段：** 正式替换已完成（离线校验通过），游戏内动画与显示测试尚未进行。

## 1. 已完成单位

共 9 个单位。统计口径为三角面数（单个模型），不含材质贴图或实际帧率。

| 单位 | 选定版本 | 原版 | 优化版 | 减少面数 | 减少比例 |
|---|---|---:|---:|---:|---:|
| 阿利·伯克级 | V3 | 29,499 | 8,137 | 21,362 | 72.4% |
| 神机营 | V2 | 10,282 | 4,514 | 5,768 | 56.1% |
| 未央宫卫士 | 最终候选 | 7,989 | 4,275 | 3,714 | 46.5% |
| 罗马禁卫军 | 最终候选 | 6,904 | 3,876 | 3,028 | 43.9% |
| 羽林禁军 | V2 | 12,974 | 7,279 | 5,695 | 43.9% |
| 主战坦克（T-72B3） | V2 | 24,800 | 11,317 | 13,483 | 54.4% |
| 折冲甲骑 | 最终候选 | 9,265 | 6,229 | 3,036 | 32.8% |
| 超级黑客（车辆） | V3 | 24,122 | 10,559 | 13,563 | 56.2% |
| 空天母舰 | V3 | 22,103 | 9,718 | 12,385 | 56.0% |
| **合计（各一模型）** | | **147,938** | **65,904** | **82,034** | **55.5%** |

## 2. 已知编队规模的渲染面数

| 单位 | 编队数量 | 原版每编队 | 优化后每编队 | 节省 |
|---|---:|---:|---:|---:|
| 神机营 | 14 | 143,948 | 63,196 | 80,752 |
| 未央宫卫士 | 12 | 95,868 | 51,300 | 44,568 |
| 罗马禁卫军 | 12 | 82,848 | 46,512 | 36,336 |
| 羽林禁军 | 6 | 77,844 | 43,674 | 34,170 |
| 主战坦克（T-72B3） | 3 | 74,400 | 33,951 | 40,449 |
| 折冲甲骑 | 6 | 55,590 | 37,374 | 18,216 |

其他三个单位未在本次记录中复核编队数量，因此不估算编队总值；不改变模组现有编队配置。

## 3. 候选文件定位

以下路径均相对于项目根目录 `D:/Civ5Projects/Units/UnitExpansion/`（斜杠可在 Windows 中替换为反斜杠）。每个单位原始 GR2、选定候选 GR2 与 Blender 工程均已核实存在。

### 1. 阿利·伯克级（V3）

- 原始文件：`Super Power - Unit Expansion/Art/Units/General/8-Information/VLS/ArleighBurkeDDG83_VLS_FWD.gr2`
- 选定 GR2：`ArtSource/ArleighBurke_VisualOptimization_V3/ArleighBurkeDDG83_V3_candidate.gr2`
- 可编辑工程：`ArtSource/ArleighBurke_VisualOptimization_V3/ArleighBurke_optimized.blend`
- 优化内容：保留整体轮廓及细小零件形状；选用 V3 而非更激进的 V2。

### 2. 神机营（V2）

- 原始文件：`Super Power - Unit Expansion/Art/Units/Policy/04-Patronage/Shenji Musketeer/shenji_armor09_v2.gr2`
- 选定 GR2：`ArtSource/Shenji_VisualOptimization_V2/shenji_visual_candidate.gr2`
- 可编辑工程：`ArtSource/Shenji_VisualOptimization_V2/shenji_visual_optimized.blend`
- 优化内容：低模脸与身体；第二版仅精简独立游戏道具外观，人物网格原样保留。

### 3. 未央宫卫士（最终候选）

- 原始文件：`Super Power - Unit Expansion/Art/Units/Policy/00-Tradition/Han_WeiShi/han_weishi.gr2`
- 选定 GR2：`ArtSource/HanWeiShi_VisualOptimization/han_weishi_visual_candidate.gr2`
- 可编辑工程：`ArtSource/HanWeiShi_VisualOptimization/han_weishi_visual_optimized.blend`
- 优化内容：头部 4,118 → 404 面，其余四块网格不变；绑定姿态对照通过。

### 4. 罗马禁卫军（最终候选）

- 原始文件：`Super Power - Unit Expansion/Art/Units/Policy/00-Tradition/Praetorian_Guard_Rome/Praetorian_Guard_Rome.gr2`
- 选定 GR2：`ArtSource/Praetorian_VisualOptimization/praetorian_visual_candidate.gr2`
- 可编辑工程：`ArtSource/Praetorian_VisualOptimization/praetorian_visual_optimized.blend`
- 优化内容：精简肩甲、身体、头盔与脸部，保留盔缨及两块原网格。

### 5. 羽林禁军（V2）

- 原始文件：`Super Power - Unit Expansion/Art/Units/Policy/02-Honor/YuLinQi/yulinqi.gr2`
- 选定 GR2：`ArtSource/YuLinQi_VisualOptimization_V2/yulinqi_visual_candidate.gr2`
- 可编辑工程：`ArtSource/YuLinQi_VisualOptimization_V2/yulinqi_visual_optimized.blend`
- 优化内容：脸部 4,082 → 383 面；V2 双手与其余六块网格不变。

### 6. 主战坦克（T-72B3）（V2）

- 原始文件：`Super Power - Unit Expansion/Art/Units/General/7-PostModern/T72B3/T72B3.gr2`
- 选定 GR2：`ArtSource/T72B3_VisualOptimization_V2/t72b3_visual_candidate.gr2`
- 可编辑工程：`ArtSource/T72B3_VisualOptimization_V2/t72b3_visual_optimized.blend`
- 优化内容：仅优化游戏装饰几何，保留主体外观、材质及绑定。

### 7. 折冲甲骑（最终候选）

- 原始文件：`Super Power - Unit Expansion/Art/Units/Unique/China/IronCavalry/China_IronCavalry.gr2`
- 选定 GR2：`ArtSource/IronCavalry_VisualOptimization/iron_cavalry_visual_candidate.gr2`
- 可编辑工程：`ArtSource/IronCavalry_VisualOptimization/iron_cavalry_visual_optimized.blend`
- 优化内容：优化甲片、布料、头盔与披帛，马匹、双手和面部保留原样。

### 8. 超级黑客（车辆）（V3）

- 原始文件：`Super Power - Unit Expansion/Art/Units/General/9-Future/M977ghost/M997_HEMTT.gr2`
- 选定 GR2：`ArtSource/M997_VisualOptimization_V3/m997_visual_candidate.gr2`
- 可编辑工程：`ArtSource/M997_VisualOptimization_V3/m997_visual_optimized.blend`
- 优化内容：V3 精简小装饰，保留车轮、主要轮廓及醒目灯饰；V2 另存。

### 9. 空天母舰（V3）

- 原始文件：`Super Power - Unit Expansion/Art/Units/Policy/09-Freedom/HeliCarrier/ShieldHelicarrier.gr2`
- 选定 GR2：`ArtSource/HeliCarrier_VisualOptimization_V3/helicarrier_visual_candidate.gr2`
- 可编辑工程：`ArtSource/HeliCarrier_VisualOptimization_V3/helicarrier_visual_optimized.blend`
- 优化内容：保留甲板跑道标线与外观轮廓，减少其他游戏视觉网格。

## 4. 状态与后续注意事项

- 2027-01-02 已完成正式替换：9 个单位的正式模组 GR2 已由选定候选覆盖，原版 GR2 已备份。本轮仅替换 GR2，未改动 `.fxsxml`、动画、贴图与其他资源。旧版本候选继续保留。
- 替换范围：
  - 正式模组源码目录 `Super Power - Unit Expansion/`（第 3 节所列 9 个原始文件路径）。
  - `Build/Super Power - Unit Expansion/` 与 `Build/Super Power - Unit Expansion (v 7)/` 两个构建副本。
  - 已安装模组 `E:/Documents/My Games/Sid Meier's Civilization 5/MODS/Super Power - Unit Expansion (v 7)/`（游戏当前加载的副本）。
- 原版备份位置：`ArtSource/_OfficialReplace_Backup_2027-01-02/`，按原相对路径镜像保存 9 个原版 GR2。`manifest_before_replace.json` 记录原版与候选 SHA-256，`manifest_after_replace.json` 记录替换后哈希，`manifest_deployed_sync.json` 记录各部署副本同步前后哈希。
- 回滚方法：将备份目录中的 9 个 GR2 按相对路径分别复制回上述正式模组源码、两个 Build 副本与已安装 MODS 目录，即可恢复替换前状态。
- 未改动：`Packages/Super Power - Unit Expansion (v 7).civ5mod` 分发包未重建；`Build/Emperor Song Dynasty - Yue Fei` 等其他模组目录未同步。
- 离线校验结果（2027-01-02）：对 9 个新正式 GR2 与 9 个备份原版 GR2 用 NB2CLI 回读并导出 NB2，三角面数与原版/优化版表格逐项吻合；网格数、材质数、骨骼数均与各自原版一致；8 个单位的骨架段逐字节相同，阿利·伯克级仅浮点舍入差（位置最大约 1.4e-5，另有一处四元数等价符号翻转）。Blender 5.3 无头导入 9 个新 GR2 均成功，三角面数一致，无无效顶点组、无未加权顶点，各网格均带骨架修改器，导入后姿态骨骼均为静止（绑定）姿态。
- 仍需人工完成：进入游戏实测 9 个单位的待机/移动等动画与显示，确认无误后再提交或分发；若需分发更新后的 `.civ5mod`，需重新构建打包。离线检查不能代替实际游戏动画测试。
- 郑和宝船按用户决定跳过；未绑定实际单位的 055_VLS 暂不处理。
