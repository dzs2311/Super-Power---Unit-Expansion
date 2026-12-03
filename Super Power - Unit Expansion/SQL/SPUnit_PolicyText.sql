-- 政策开门描述：在原有帮助文本后追加本模组解锁说明（标准化行式）
-- 行式：解锁单位／三选一／各选 1 支／<道名>：单位／<文明>文明：X代替Y／需完成项目
-- 单位名用 [COLOR_CYAN]，与单位自身文本一致；被 UU 顶替的单位不列入主名单

UPDATE Language_zh_CN SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]解锁单位：[COLOR_CYAN]禁卫军[/COLOR]、[COLOR_CYAN]未央宫卫士[/COLOR]。[NEWLINE]罗马文明：[COLOR_CYAN]赫拉克勒斯卫队[/COLOR]代替[COLOR_CYAN]禁卫军[/COLOR]。'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_TRADITION_HELP' AND COALESCE(Text, '') NOT LIKE '%赫拉克勒斯卫队%';

UPDATE Language_en_US SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]Unlocks: [COLOR_CYAN]禁卫军[/COLOR], [COLOR_CYAN]未央宫卫士[/COLOR].[NEWLINE]Rome: [COLOR_CYAN]赫拉克勒斯卫队[/COLOR] replaces the [COLOR_CYAN]禁卫军[/COLOR].'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_TRADITION_HELP' AND COALESCE(Text, '') NOT LIKE '%赫拉克勒斯卫队%';

UPDATE Language_zh_CN SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]解锁单位：[COLOR_CYAN]帝国骑士[/COLOR]、[COLOR_CYAN]采邑骑士[/COLOR]、[COLOR_CYAN]涌泉守卫[/COLOR]。'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_LIBERTY_HELP' AND COALESCE(Text, '') NOT LIKE '%帝国骑士%';

UPDATE Language_en_US SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]Unlocks: [COLOR_CYAN]帝国骑士[/COLOR], [COLOR_CYAN]采邑骑士[/COLOR], [COLOR_CYAN]涌泉守卫[/COLOR].'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_LIBERTY_HELP' AND COALESCE(Text, '') NOT LIKE '%帝国骑士%';

UPDATE Language_zh_CN SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]解锁单位：[COLOR_CYAN]羽林禁军[/COLOR]、[COLOR_CYAN]洛汗骠骑[/COLOR]。[NEWLINE]拜占庭文明：[COLOR_CYAN]皇家近卫[/COLOR]代替[COLOR_CYAN]羽林禁军[/COLOR]。[NEWLINE]波斯文明：[COLOR_CYAN]圣殒骑兵[/COLOR]代替[COLOR_CYAN]羽林禁军[/COLOR]。'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_HONOR_HELP' AND COALESCE(Text, '') NOT LIKE '%羽林禁军%';

UPDATE Language_en_US SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]Unlocks: [COLOR_CYAN]羽林禁军[/COLOR], [COLOR_CYAN]洛汗骠骑[/COLOR].[NEWLINE]Byzantium: [COLOR_CYAN]皇家近卫[/COLOR] replaces the [COLOR_CYAN]羽林禁军[/COLOR].[NEWLINE]Persia: [COLOR_CYAN]圣殒骑兵[/COLOR] replaces the [COLOR_CYAN]羽林禁军[/COLOR].'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_HONOR_HELP' AND COALESCE(Text, '') NOT LIKE '%羽林禁军%';

UPDATE Language_zh_CN SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]解锁单位：[COLOR_CYAN]十字战车[/COLOR]。[NEWLINE]三选一：天主的旨意 / 守卫信仰，援助苦难 / 帮助、救治、守卫。[NEWLINE]天主的旨意：[COLOR_CYAN]步行圣殿骑士[/COLOR]、[COLOR_CYAN]圣殿骑士[/COLOR]。[NEWLINE]守卫信仰，援助苦难：[COLOR_CYAN]步行医院骑士[/COLOR]、[COLOR_CYAN]医院骑士[/COLOR]。[NEWLINE]帮助、救治、守卫：[COLOR_CYAN]步行条顿骑士[/COLOR]、[COLOR_CYAN]条顿骑士[/COLOR]。'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_PIETY_HELP' AND COALESCE(Text, '') NOT LIKE '%三选一：天主的旨%';

UPDATE Language_en_US SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]Unlocks: [COLOR_CYAN]十字战车[/COLOR].[NEWLINE]Choose one: 天主的旨意 / 守卫信仰，援助苦难 / 帮助、救治、守卫.[NEWLINE]天主的旨意: [COLOR_CYAN]步行圣殿骑士[/COLOR], [COLOR_CYAN]圣殿骑士[/COLOR].[NEWLINE]守卫信仰，援助苦难: [COLOR_CYAN]步行医院骑士[/COLOR], [COLOR_CYAN]医院骑士[/COLOR].[NEWLINE]帮助、救治、守卫: [COLOR_CYAN]步行条顿骑士[/COLOR], [COLOR_CYAN]条顿骑士[/COLOR].'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_PIETY_HELP' AND COALESCE(Text, '') NOT LIKE '%Choose o%';

UPDATE Language_zh_CN SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]三选一：奥古斯都之路 / 巴西琉斯之道 / 神州天子之权。[NEWLINE]奥古斯都之路：[COLOR_CYAN]★将军卫队[/COLOR]、[COLOR_CYAN]∏辅助克里特弓箭手[/COLOR]、[COLOR_CYAN]∏拉丁同盟军团[/COLOR]。[NEWLINE]巴西琉斯之道：[COLOR_CYAN]★靖抚甲骑[/COLOR]、[COLOR_CYAN]∏拜占庭喷火兵[/COLOR]、[COLOR_CYAN]∏海洋之火[/COLOR]。[NEWLINE]神州天子之权：[COLOR_CYAN]★宝船旗舰[/COLOR]、[COLOR_CYAN]∏神机营[/COLOR]、[COLOR_CYAN]∏同盟征召护卫舰[/COLOR]。'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_PATRONAGE_HELP' AND COALESCE(Text, '') NOT LIKE '%三选一：奥古斯都%';

UPDATE Language_en_US SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]Choose one: 奥古斯都之路 / 巴西琉斯之道 / 神州天子之权.[NEWLINE]奥古斯都之路: [COLOR_CYAN]★将军卫队[/COLOR], [COLOR_CYAN]∏辅助克里特弓箭手[/COLOR], [COLOR_CYAN]∏拉丁同盟军团[/COLOR].[NEWLINE]巴西琉斯之道: [COLOR_CYAN]★靖抚甲骑[/COLOR], [COLOR_CYAN]∏拜占庭喷火兵[/COLOR], [COLOR_CYAN]∏海洋之火[/COLOR].[NEWLINE]神州天子之权: [COLOR_CYAN]★宝船旗舰[/COLOR], [COLOR_CYAN]∏神机营[/COLOR], [COLOR_CYAN]∏同盟征召护卫舰[/COLOR].'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_PATRONAGE_HELP' AND COALESCE(Text, '') NOT LIKE '%Choose o%';

UPDATE Language_zh_CN SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]解锁单位：[COLOR_CYAN]达·芬奇坦克[/COLOR]、[COLOR_CYAN]达·芬奇飞行器[/COLOR]、[COLOR_CYAN]达·芬奇机关炮[/COLOR]。'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_AESTHETICS_HELP' AND COALESCE(Text, '') NOT LIKE '%达·芬奇飞行器%';

UPDATE Language_en_US SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]Unlocks: [COLOR_CYAN]达·芬奇坦克[/COLOR], [COLOR_CYAN]达·芬奇飞行器[/COLOR], [COLOR_CYAN]达·芬奇机关炮[/COLOR].'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_AESTHETICS_HELP' AND COALESCE(Text, '') NOT LIKE '%达·芬奇飞行器%';

UPDATE Language_zh_CN SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]各选 1 支：中古佣兵团 / 启蒙佣兵团。[NEWLINE]中古佣兵团：[COLOR_CYAN]瓦兰吉佣兵[/COLOR]、[COLOR_CYAN]热那亚弩手[/COLOR]、[COLOR_CYAN]瑞士佣兵[/COLOR]、[COLOR_CYAN]装甲骑兵[/COLOR]、[COLOR_CYAN]战争车垒[/COLOR]。[NEWLINE]启蒙佣兵团：[COLOR_CYAN]黑森佣兵[/COLOR]、[COLOR_CYAN]私掠舰[/COLOR]、[COLOR_CYAN]倭寇帆船[/COLOR]、[COLOR_CYAN]南洋海盗船[/COLOR]、[COLOR_CYAN]铁人军[/COLOR]。'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_COMMERCE_HELP' AND COALESCE(Text, '') NOT LIKE '%各选 1 支：中%';

UPDATE Language_en_US SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]Choose one of each: 中古佣兵团 / 启蒙佣兵团.[NEWLINE]中古佣兵团: [COLOR_CYAN]瓦兰吉佣兵[/COLOR], [COLOR_CYAN]热那亚弩手[/COLOR], [COLOR_CYAN]瑞士佣兵[/COLOR], [COLOR_CYAN]装甲骑兵[/COLOR], [COLOR_CYAN]战争车垒[/COLOR].[NEWLINE]启蒙佣兵团: [COLOR_CYAN]黑森佣兵[/COLOR], [COLOR_CYAN]私掠舰[/COLOR], [COLOR_CYAN]倭寇帆船[/COLOR], [COLOR_CYAN]南洋海盗船[/COLOR], [COLOR_CYAN]铁人军[/COLOR].'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_COMMERCE_HELP' AND COALESCE(Text, '') NOT LIKE '%Choose o%';

UPDATE Language_zh_CN SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]解锁单位：[COLOR_CYAN]福船[/COLOR]、[COLOR_CYAN]纵火帆船[/COLOR]。'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_EXPLORATION_HELP' AND COALESCE(Text, '') NOT LIKE '%纵火帆船%';

UPDATE Language_en_US SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]Unlocks: [COLOR_CYAN]福船[/COLOR], [COLOR_CYAN]纵火帆船[/COLOR].'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_EXPLORATION_HELP' AND COALESCE(Text, '') NOT LIKE '%纵火帆船%';

UPDATE Language_zh_CN SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]解锁单位：[COLOR_CYAN]热气球[/COLOR]。'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_RATIONALISM_HELP' AND COALESCE(Text, '') NOT LIKE '%热气球%';

UPDATE Language_en_US SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]Unlocks: [COLOR_CYAN]热气球[/COLOR].'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_RATIONALISM_HELP' AND COALESCE(Text, '') NOT LIKE '%热气球%';

UPDATE Language_zh_CN SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]解锁单位：[COLOR_CYAN]装甲掷弹兵[/COLOR]。[NEWLINE]需完成项目：[COLOR_CYAN]超级要塞（海上堡垒）[/COLOR]、[COLOR_CYAN]超级要塞（天空堡垒）[/COLOR]。'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_AUTOCRACY_HELP' AND COALESCE(Text, '') NOT LIKE '%超级要塞（海上堡%';

UPDATE Language_en_US SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]Unlocks: [COLOR_CYAN]装甲掷弹兵[/COLOR].[NEWLINE]Requires project: [COLOR_CYAN]超级要塞（海上堡垒）[/COLOR], [COLOR_CYAN]超级要塞（天空堡垒）[/COLOR].'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_AUTOCRACY_HELP' AND COALESCE(Text, '') NOT LIKE '%超级要塞（海上堡%';

UPDATE Language_zh_CN SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]解锁单位：[COLOR_CYAN]喷火式战斗机[/COLOR]、[COLOR_CYAN]长滩号核动力巡洋舰[/COLOR]。[NEWLINE]需完成项目：[COLOR_CYAN]空天母舰[/COLOR]。'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_FREEDOM_HELP' AND COALESCE(Text, '') NOT LIKE '%长滩号核动力巡洋%';

UPDATE Language_en_US SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]Unlocks: [COLOR_CYAN]喷火式战斗机[/COLOR], [COLOR_CYAN]长滩号核动力巡洋舰[/COLOR].[NEWLINE]Requires project: [COLOR_CYAN]空天母舰[/COLOR].'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_FREEDOM_HELP' AND COALESCE(Text, '') NOT LIKE '%长滩号核动力巡洋%';

UPDATE Language_zh_CN SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]解锁单位：[COLOR_CYAN]KV-2[/COLOR]、[COLOR_CYAN]Su47[/COLOR]。[NEWLINE]需完成项目：[COLOR_CYAN]帝王炎黄坦克[/COLOR]、[COLOR_CYAN]鹰击055[/COLOR]。'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_ORDER_HELP' AND COALESCE(Text, '') NOT LIKE '%帝王炎黄坦克%';

UPDATE Language_en_US SET Text = COALESCE(Text, '') || '[NEWLINE][NEWLINE]Unlocks: [COLOR_CYAN]KV-2[/COLOR], [COLOR_CYAN]Su47[/COLOR].[NEWLINE]Requires project: [COLOR_CYAN]帝王炎黄坦克[/COLOR], [COLOR_CYAN]鹰击055[/COLOR].'
 WHERE Tag = 'TXT_KEY_POLICY_BRANCH_ORDER_HELP' AND COALESCE(Text, '') NOT LIKE '%帝王炎黄坦克%';
