// GENERATED CODE - DO NOT MODIFY BY HAND.
// Source: scripts/plugins/generate_bundled.dart
// Run: dart run scripts/plugins/generate_bundled.dart

const String bundledDirectoryJson =
    r'''[{"id":"luminous.safety-tip","name":{"zh-CN":"用药安全提示","en-US":"Medication safety tip"},"description":{"zh-CN":"在用药页展示经审核的用药安全提示卡片。","en-US":"Shows a curated medication safety tip card on the medicine surface."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.safety-tip/","permissions":[{"scope":"medicine.read","resources":["safety-tips"],"reason":"加载用药安全提示文案"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"components":[{"id":"safety.tip_card","surfaces":["medicine"],"sizes":["compact","regular","wide"]}]},"dependencies":{"plugins":[]}},{"id":"luminous.ocr","name":{"zh-CN":"药盒 OCR","en-US":"Medicine box OCR"},"description":{"zh-CN":"设备端离线 OCR，用于识别药盒文字。关闭后仍保留 AI 识别入口。","en-US":"On-device OCR for medicine box text. Disabling keeps the AI recognition path."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.ocr/","permissions":[{"scope":"device.camera","reason":"拍摄药盒照片以供本地 OCR"},{"scope":"device.storage","resources":["ocr-models"],"reason":"下载并校验本地 OCR 模型"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{"models":[{"id":"paddle-ocr","kind":"on-device"}],"actions":[{"id":"scan.ocr","title":{"zh-CN":"药盒 OCR 识别","en-US":"Medicine box OCR scan"},"description":{"zh-CN":"在药盒扫描中提供设备端 OCR 文字识别入口","en-US":"Adds the on-device OCR method to medicine box scanning"}}]},"dependencies":{"plugins":["luminous.medicine-core"]}},{"id":"luminous.medication-skill","name":{"zh-CN":"用药助手技能","en-US":"Medication coach skill"},"description":{"zh-CN":"向助手注入用药安全沟通技能（SKILL.md）。启用后同步到你的技能列表。","en-US":"Adds a medication-safety coaching skill (SKILL.md) to the assistant. Enabling syncs it into your skills list."},"publisher":"luminous","tier":"official","kind":"declarative","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.medication-skill/","permissions":[{"scope":"assistant.skills","resources":["medication-safety-coach"],"reason":"安装并启用用药安全沟通技能"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"skills":[{"path":"skills/medication-safety-coach/SKILL.md"}]},"dependencies":{"plugins":[]}},{"id":"luminous.dose-skills","name":{"zh-CN":"用药照护技能包","en-US":"Dose care skills"},"description":{"zh-CN":"向助手注入补药规划与依从解读两项技能（SKILL.md）。启用后同步到你的技能列表。","en-US":"Adds refill planning and adherence-explainer skills (SKILL.md) to the assistant. Enabling syncs them into your skills list."},"publisher":"luminous","tier":"official","kind":"declarative","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.dose-skills/","permissions":[{"scope":"assistant.skills","resources":["refill-coach","adherence-coach"],"reason":"安装并启用补药与依从解读技能"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"skills":[{"path":"skills/refill-coach/SKILL.md"},{"path":"skills/adherence-coach/SKILL.md"}]},"dependencies":{"plugins":[]}},{"id":"luminous.notes-connector","name":{"zh-CN":"笔记 MCP 预设","en-US":"Notes MCP preset"},"description":{"zh-CN":"安装远程笔记 MCP 连接器预设。启用后写入连接器列表，仍需你填写令牌或完成登录。","en-US":"Installs a remote notes MCP connector preset. Enabling adds it to connectors; you still provide a token or sign in."},"publisher":"luminous","tier":"official","kind":"declarative","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.notes-connector/","permissions":[{"scope":"assistant.connectors","resources":["notes"],"reason":"添加笔记 MCP 连接器预设"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":["mcp.example.com"]},"contributions":{"connectors":[{"slug":"notes","displayName":"Notes","url":"https://mcp.example.com/notes","authMode":"oauth","transport":"streamableHttp"}]},"dependencies":{"plugins":[]}},{"id":"luminous.today-focus-layout","name":{"zh-CN":"今日专注布局","en-US":"Today focus layout"},"description":{"zh-CN":"启用后把「今日」表面换成精简布局（问候、主建议、快捷操作）。关闭不会自动还原你已改过的布局。","en-US":"Enabling applies a focused Today layout (greeting, primary suggestion, quick actions). Disabling does not restore a layout you already customized."},"publisher":"luminous","tier":"official","kind":"declarative","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.today-focus-layout/","permissions":[{"scope":"layout.write","resources":["today"],"reason":"将今日页布局替换为专注模板"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"layoutTemplates":[{"id":"today-focus","surface":"today","path":"layouts/today-focus.json"}]},"dependencies":{"plugins":[]}},{"id":"luminous.lifestyle-rules","name":{"zh-CN":"生活方式建议规则","en-US":"Lifestyle suggestion rules"},"description":{"zh-CN":"控制饮水不足、饮食失衡、症状恶化等生活方式建议规则。关闭后这些规则不再参与今日建议。","en-US":"Gates water, diet imbalance, and deteriorating-symptom suggestion rules. Disabling stops those rules from contributing to Today suggestions."},"publisher":"luminous","tier":"official","kind":"declarative","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.lifestyle-rules/","permissions":[{"scope":"suggestion.rules","resources":["lifestyle"],"reason":"启用或关闭生活方式类建议规则包"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{"rules":[{"path":"rules/lifestyle.json"}]},"dependencies":{"plugins":[]}},{"id":"luminous.health-ping-tool","name":{"zh-CN":"健康连通检测工具","en-US":"Health ping tool"},"description":{"zh-CN":"在 Lucent 侧注册 plugin_health_ping 工具，供助手探测官方插件 tools 通路是否可用。","en-US":"Registers plugin_health_ping on Lucent so the assistant can probe the official plugin tools pathway."},"publisher":"luminous","tier":"official","kind":"server","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.health-ping-tool/","permissions":[{"scope":"assistant.tools","resources":["plugin_health_ping"],"reason":"向助手注册官方插件服务端工具"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"tools":[{"name":"plugin_health_ping","description":"Return a short acknowledgement that the official plugin tools pathway is available for this user.","inputSchema":{"type":"object","properties":{},"additionalProperties":false}}]},"dependencies":{"plugins":[]}},{"id":"luminous.medicine-graph","name":{"zh-CN":"用药关系图","en-US":"Medication graph cards"},"description":{"zh-CN":"在用药页组件目录中启用十张药理关系图卡片，可自行编排进布局。","en-US":"Enables ten pharmacology graph cards in the medicine catalog for custom layouts."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.medicine-graph/","permissions":[{"scope":"medicine.read","resources":["graph"],"reason":"加载用药组合的药理关系图"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"components":[{"id":"dose.medication_overview","surfaces":["medicine"],"sizes":["compact","regular","wide"]},{"id":"dose.mechanism_paths","surfaces":["medicine"],"sizes":["compact","regular","wide"]},{"id":"dose.shared_targets","surfaces":["medicine"],"sizes":["compact","regular","wide"]},{"id":"dose.cascade_paths","surfaces":["medicine"],"sizes":["compact","regular","wide"]},{"id":"dose.enzyme_duels","surfaces":["medicine"],"sizes":["compact","regular","wide"]},{"id":"dose.drug_actions","surfaces":["medicine"],"sizes":["compact","regular","wide"]},{"id":"dose.transport_routes","surfaces":["medicine"],"sizes":["compact","regular","wide"]},{"id":"dose.substitutes","surfaces":["medicine"],"sizes":["compact","regular","wide"]},{"id":"dose.shortest_routes","surfaces":["medicine"],"sizes":["compact","regular","wide"]},{"id":"dose.target_drugs","surfaces":["medicine"],"sizes":["compact","regular","wide"]}]},"dependencies":{"plugins":[]}},{"id":"luminous.medicine-focus-layout","name":{"zh-CN":"用药专注布局","en-US":"Medicine focus layout"},"description":{"zh-CN":"启用后把「用药」表面换成精简布局（药箱、今日计划、安全引擎）。关闭不会自动还原你已改过的布局。","en-US":"Enabling applies a focused Medicine layout (drug box, today's plan, safety engine). Disabling does not restore a layout you already customized."},"publisher":"luminous","tier":"official","kind":"declarative","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.medicine-focus-layout/","permissions":[{"scope":"layout.write","resources":["medicine"],"reason":"将用药页布局替换为专注模板"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"layoutTemplates":[{"id":"medicine-focus","surface":"medicine","path":"layouts/medicine-focus.json"}]},"dependencies":{"plugins":[]}},{"id":"luminous.review-event-lite","name":{"zh-CN":"回顾事件精简布局","en-US":"Review event-lite layout"},"description":{"zh-CN":"启用后把「回顾」表面换成事件精简布局（周期开关、覆盖率、值得注意与事件四段）。关闭不会自动还原你已改过的布局。","en-US":"Enabling applies a lean Review layout (period switch, coverage, noteworthy, and event sections). Disabling does not restore a layout you already customized."},"publisher":"luminous","tier":"official","kind":"declarative","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.review-event-lite/","permissions":[{"scope":"layout.write","resources":["review"],"reason":"将回顾页布局替换为事件精简模板"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"layoutTemplates":[{"id":"review-event-lite","surface":"review","path":"layouts/review-event-lite.json"}]},"dependencies":{"plugins":[]}},{"id":"luminous.adherence","name":{"zh-CN":"用药依从","en-US":"Dose adherence"},"description":{"zh-CN":"在回顾页组件目录中提供近 7 天与本月用药依从卡片，可自行编排进布局。","en-US":"Adds a rolling 7-day and current-month dose adherence card to the review catalog for custom layouts."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.adherence/","permissions":[{"scope":"medicine.read","resources":["dose-logs"],"reason":"读取用药打卡记录计算依从率"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"components":[{"id":"dose.adherence","surfaces":["review"],"sizes":["compact","regular","wide"]}]},"dependencies":{"plugins":[]}},{"id":"luminous.record-quick-layout","name":{"zh-CN":"记录快记布局","en-US":"Record quick-capture layout"},"description":{"zh-CN":"启用后把「记录」表面换成快记布局（日期条、快捷录入、当日时间线）。关闭不会自动还原你已改过的布局。","en-US":"Enabling applies a quick-capture Record layout (date bar, quick entry, today's timeline). Disabling does not restore a layout you already customized."},"publisher":"luminous","tier":"official","kind":"declarative","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.record-quick-layout/","permissions":[{"scope":"layout.write","resources":["record"],"reason":"将记录页布局替换为快记模板"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"layoutTemplates":[{"id":"record-quick","surface":"record","path":"layouts/record-quick.json"}]},"dependencies":{"plugins":[]}},{"id":"luminous.food-drug-care","name":{"zh-CN":"饮食用药注意","en-US":"Food–drug guidance"},"description":{"zh-CN":"注册 plugin_food_drug_interactions 工具并附带饮食用药注意解读技能，帮助助手依据 DrugBank 饮食相互作用字段回答吃喝与服药的关系。","en-US":"Registers plugin_food_drug_interactions and a coaching skill so the assistant can explain food–drug interactions from DrugBank fields."},"publisher":"luminous","tier":"official","kind":"server","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.food-drug-care/","permissions":[{"scope":"assistant.tools","resources":["plugin_food_drug_interactions"],"reason":"向助手注册饮食与用药相互作用查询工具"},{"scope":"assistant.skills","resources":["food-drug-coach"],"reason":"安装并启用饮食用药注意解读技能"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"tools":[{"name":"plugin_food_drug_interactions","description":"Look up DrugBank food–drug interaction notes for one medicine by name or DrugBank ID.","inputSchema":{"type":"object","properties":{"medicine":{"type":"string","description":"Medicine name to resolve, for example \"warfarin\"."},"drugbankId":{"type":"string","description":"DrugBank ID when already known, for example \"DB00682\"."}},"additionalProperties":false}}],"skills":[{"path":"skills/food-drug-coach/SKILL.md"}]},"dependencies":{"plugins":[]}},{"id":"luminous.health-kit","name":{"zh-CN":"健康扩展组件包","en-US":"Health widgets kit"},"description":{"zh-CN":"在记录页组件目录中提供健康热力图、指标进度、饮水组件、水滴进度计、习惯进度环、目标环、趋势图、柱状图、体重趋势、睡眠摘要与睡眠分期图，可自行编排进布局。","en-US":"Adds health heatmap, measurement progress, hydration widgets, water drop gauge, habit progress ring, goal ring, trend and bar charts, weight trend, sleep summary, and sleep stages to the Record catalog."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.health-kit/","permissions":[{"scope":"record.read","resources":["daily_records"],"reason":"读取当日记录展示趋势、饮水与睡眠图表"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"components":[{"id":"calendar.heatmap","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"trend.measurement_progress","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"water.hydration_tile","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"water.drop_gauge","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"habit.progress_ring","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"health.goal_ring","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"health.trend_chart","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"water.week_bars","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"health.bar_chart","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"health.sleep_chart","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"vitals.weight_trend","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"sleep.summary_card","surfaces":["record"],"sizes":["compact","regular","wide"]}]},"dependencies":{"plugins":[]}},{"id":"luminous.meal-kit","name":{"zh-CN":"饮食营养组件包","en-US":"Nutrition widgets kit"},"description":{"zh-CN":"在记录页组件目录中提供餐单计划摘要、餐食摘要、宏量营养环与三大营养素目标条，可自行编排进布局。","en-US":"Adds meal-plan summary, meal nutrition summary, macro breakdown, and nutrient target bars to the Record catalog."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.meal-kit/","permissions":[{"scope":"record.read","resources":["daily_records"],"reason":"读取当日餐食记录展示营养摘要与宏量目标"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"components":[{"id":"meal.nutrition_card","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"meal.plan_summary","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"meal.macro_breakdown","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"meal.nutrient_target_bars","surfaces":["record"],"sizes":["compact","regular","wide"]}]},"dependencies":{"plugins":[]}},{"id":"luminous.labs-kit","name":{"zh-CN":"化验报告组件包","en-US":"Lab reports kit"},"description":{"zh-CN":"在记录页组件目录中提供化验趋势带、结果行、文档行、报告时间线、指标卡、生命体征趋势图与跨报告对比表。","en-US":"Adds lab trends, result rows, document row, report timeline, biomarker cards, vital trend charts, and cross-report comparison tables to the Record catalog."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.labs-kit/","permissions":[{"scope":"record.read","resources":["labs"],"reason":"读取化验报告与指标趋势展示组件"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"components":[{"id":"lab.trend_band","surfaces":["record","review"],"sizes":["compact","regular","wide"]},{"id":"lab.result_rows","surfaces":["record","review"],"sizes":["compact","regular","wide"]},{"id":"records.document_row","surfaces":["record","review"],"sizes":["compact","regular","wide"]},{"id":"timeline.documents","surfaces":["record","review"],"sizes":["compact","regular","wide"]},{"id":"lab.biomarker_card","surfaces":["record","review"],"sizes":["compact","regular","wide"]},{"id":"lab.comparison_table","surfaces":["record","review"],"sizes":["compact","regular","wide"]},{"id":"vitals.trend_chart","surfaces":["record","review"],"sizes":["compact","regular","wide"]}]},"dependencies":{"plugins":[]}},{"id":"luminous.meds-kit","name":{"zh-CN":"用药扩展组件包","en-US":"Medication widgets kit"},"description":{"zh-CN":"在记录页组件目录中提供药品库存卡、泡罩板、减量计划时间线与月度服药历史日历。","en-US":"Adds a medicine stock card, blister strip, taper timeline, and monthly dose history calendar to the Record catalog."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.meds-kit/","permissions":[{"scope":"record.read","resources":["meds"],"reason":"读取用药库存、减量计划与剂量历史展示组件"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"components":[{"id":"drug.blister_strip","surfaces":["record","medicine","today"],"sizes":["compact","regular","wide"]},{"id":"drug.stock_card","surfaces":["record","medicine","today"],"sizes":["compact","regular","wide"]},{"id":"dose.taper_timeline","surfaces":["record","medicine"],"sizes":["compact","regular","wide"]},{"id":"dose.history_calendar","surfaces":["record","medicine","review"],"sizes":["compact","regular","wide"]}]},"dependencies":{"plugins":[]}},{"id":"luminous.cycle-kit","name":{"zh-CN":"周期记录组件包","en-US":"Cycle tracking kit"},"description":{"zh-CN":"在记录页组件目录中提供周期阶段卡、周期日历、症状标签与经期流量选择器。","en-US":"Adds cycle phase cards, a cycle calendar, symptom chips, and a period flow picker to the Record catalog."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.cycle-kit/","permissions":[{"scope":"record.read","resources":["cycle"],"reason":"读取周期事件展示日历、症状标签与流量"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"components":[{"id":"cycle.phase_cards","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"cycle.calendar","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"cycle.symptom_chips","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"cycle.flow_picker","surfaces":["record"],"sizes":["compact","regular","wide"]}]},"dependencies":{"plugins":[]}},{"id":"luminous.workout-kit","name":{"zh-CN":"运动组件包","en-US":"Workout widgets kit"},"description":{"zh-CN":"在记录页组件目录中提供肌群图、动作库与运动轨迹预览，可自行编排进布局。","en-US":"Adds a muscle map, exercise library, and activity route preview to the Record catalog."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.workout-kit/","permissions":[{"scope":"record.read","resources":["daily_records"],"reason":"读取活动记录与轨迹、展示肌群图与动作库"}],"removable":true,"safetyCritical":false,"defaultEnabled":false,"network":{"allowedDomains":[]},"contributions":{"components":[{"id":"body.anatomy_map","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"workout.exercise_library","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"workout.route_preview","surfaces":["record"],"sizes":["compact","regular","wide"]}]},"dependencies":{"plugins":[]}},{"id":"luminous.today-core","name":{"zh-CN":"今日核心组件","en-US":"Today core components"},"description":{"zh-CN":"提供今日页的问候、建议、指标摘要、健康事件、观察指标与快捷操作等核心组件。","en-US":"Provides the greeting, suggestions, metric summary, health event, observation metrics, and quick actions on Today."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.today-core/","permissions":[{"scope":"today.read","resources":["today"],"reason":"读取今日建议与健康摘要展示核心组件"},{"scope":"layout.write","resources":["today"],"reason":"将 today 表面默认布局作为插件贡献提供"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{"components":[{"id":"auth.preview_banner","surfaces":["today","review"],"sizes":["compact","regular","wide"]},{"id":"daily.greeting","surfaces":["today"],"sizes":["compact","regular","wide"]},{"id":"suggestion.primary","surfaces":["today"],"sizes":["compact","regular","wide"]},{"id":"suggestion.secondary","surfaces":["today"],"sizes":["compact","regular","wide"]},{"id":"summary.metrics","surfaces":["today"],"sizes":["compact","regular","wide"]},{"id":"health_event.active","surfaces":["today"],"sizes":["compact","regular","wide"]},{"id":"observation.metrics","surfaces":["today"],"sizes":["compact","regular","wide"]},{"id":"quick_action.strip","surfaces":["today"],"sizes":["compact","regular","wide"]}],"layoutTemplates":[{"id":"today-default","surface":"today","path":"layouts/default.json","isDefault":true}],"assets":[{"id":"default-layout","path":"layouts/default.json","kind":"layout"}],"tabs":[{"id":"today","path":"/","title":{"zh-CN":"今日","en-US":"Today"},"group":{"zh-CN":"日常","en-US":"Daily"},"icon":"house","order":0,"public":true}]},"dependencies":{"plugins":[]}},{"id":"luminous.record-core","name":{"zh-CN":"记录核心组件","en-US":"Record core components"},"description":{"zh-CN":"提供记录页的日期、快记、筛选、迷你趋势、时间线与月历等核心组件。","en-US":"Provides the date, quick entry, filters, mini trend, timeline, and month calendar on Record."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.record-core/","permissions":[{"scope":"record.read","resources":["daily_records"],"reason":"读取每日记录展示记录页核心组件"},{"scope":"layout.write","resources":["record"],"reason":"将 record 表面默认布局作为插件贡献提供"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{"components":[{"id":"calendar.strip","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"quick_entry.daily","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"filter.types","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"trend.mini","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"timeline.daily","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"calendar.month","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"quick_entry.panel","surfaces":["record"],"sizes":["compact","regular","wide"]},{"id":"filter.panel","surfaces":["record"],"sizes":["compact","regular","wide"]}],"layoutTemplates":[{"id":"record-default","surface":"record","path":"layouts/default.json","isDefault":true}],"assets":[{"id":"default-layout","path":"layouts/default.json","kind":"layout"}],"tabs":[{"id":"record","path":"/record","title":{"zh-CN":"记录","en-US":"Record"},"group":{"zh-CN":"日常","en-US":"Daily"},"icon":"notebook-pen","order":1,"public":true}]},"dependencies":{"plugins":[]}},{"id":"luminous.medicine-core","name":{"zh-CN":"用药核心组件","en-US":"Medicine core components"},"description":{"zh-CN":"提供用药页的药箱、今日计划、安全引擎与快捷操作等核心组件。","en-US":"Provides the medicine box, today schedule, safety engine, and quick actions on Medicine."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.medicine-core/","permissions":[{"scope":"medicine.read","resources":["medicine"],"reason":"读取药箱与今日用药计划展示用药页核心组件"},{"scope":"layout.write","resources":["medicine"],"reason":"将 medicine 表面默认布局作为插件贡献提供"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{"components":[{"id":"drug_box.inventory","surfaces":["medicine"],"sizes":["compact","regular","wide"]},{"id":"dose.records","surfaces":["medicine"],"sizes":["compact","regular","wide"]},{"id":"dose.safety_engine","surfaces":["medicine"],"sizes":["compact","regular","wide"]},{"id":"quick_action.medicine","surfaces":["medicine"],"sizes":["compact","regular","wide"]}],"layoutTemplates":[{"id":"medicine-default","surface":"medicine","path":"layouts/default.json","isDefault":true}],"assets":[{"id":"default-layout","path":"layouts/default.json","kind":"layout"}],"tabs":[{"id":"medicine","path":"/medicine","title":{"zh-CN":"用药","en-US":"Medicine"},"group":{"zh-CN":"知识","en-US":"Knowledge"},"icon":"pill","order":2,"public":true}]},"dependencies":{"plugins":[]}},{"id":"luminous.review-core","name":{"zh-CN":"回顾核心组件","en-US":"Review core components"},"description":{"zh-CN":"提供回顾页的周期切换、覆盖度、事件回顾、趋势与洞察等核心组件。","en-US":"Provides the period switch, coverage, event review, trends, and insights on Review."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.review-core/","permissions":[{"scope":"review.read","resources":["review"],"reason":"读取回顾数据展示回顾页核心组件"},{"scope":"layout.write","resources":["review"],"reason":"将 review 表面默认布局作为插件贡献提供"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{"components":[{"id":"period.switch","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"coverage.strip","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"overview.noteworthy","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"overview.record_guide","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"event.header","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"event.what_happened","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"overview.key_changes","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"overview.completed_actions","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"overview.next_step","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"trend.single","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"trend.multi","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"metric.grid","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"history.review","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"digest.event","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"preview.overview","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"preview.no_event_note","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"status.stale_banner","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"readiness.period","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"findings.period","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"digest.period","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"patterns.period","surfaces":["review"],"sizes":["compact","regular","wide"]},{"id":"history.suggestion","surfaces":["review"],"sizes":["compact","regular","wide"]}],"layoutTemplates":[{"id":"review-default","surface":"review","path":"layouts/default.json","isDefault":true}],"assets":[{"id":"default-layout","path":"layouts/default.json","kind":"layout"}],"tabs":[{"id":"review","path":"/review","title":{"zh-CN":"回顾","en-US":"Review"},"group":{"zh-CN":"知识","en-US":"Knowledge"},"icon":"chart-column","order":3,"public":true}]},"dependencies":{"plugins":[]}},{"id":"luminous.mine-core","name":{"zh-CN":"我的核心组件","en-US":"Mine core components"},"description":{"zh-CN":"提供「我的」页的同步横幅、账号、提醒与隐私设置等核心组件。","en-US":"Provides the sync banner, account hero, alerts, archive summary, privacy notice, reminder settings, and account security on Mine."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.mine-core/","permissions":[{"scope":"account.read","resources":["profile"],"reason":"读取账号与设置状态展示我的页核心组件"},{"scope":"layout.write","resources":["mine"],"reason":"将 mine 表面默认布局作为插件贡献提供"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{"components":[{"id":"sync.banner","surfaces":["mine"],"sizes":["compact","regular","wide"]},{"id":"account.hero","surfaces":["mine"],"sizes":["compact","regular","wide"]},{"id":"profile.alerts","surfaces":["mine"],"sizes":["compact","regular","wide"]},{"id":"archive.summary","surfaces":["mine"],"sizes":["compact","regular","wide"]},{"id":"privacy.notice","surfaces":["mine"],"sizes":["compact","regular","wide"]},{"id":"reminder.settings","surfaces":["mine"],"sizes":["compact","regular","wide"]},{"id":"account.security","surfaces":["mine"],"sizes":["compact","regular","wide"]}],"layoutTemplates":[{"id":"mine-default","surface":"mine","path":"layouts/default.json","isDefault":true}],"assets":[{"id":"default-layout","path":"layouts/default.json","kind":"layout"}],"tabs":[{"id":"mine","path":"/mine","title":{"zh-CN":"我的","en-US":"Mine"},"group":{"zh-CN":"账户","en-US":"Account"},"icon":"user-round","order":4,"public":true}]},"dependencies":{"plugins":[]}},{"id":"luminous.assistant-core","name":{"zh-CN":"助手核心","en-US":"Assistant core"},"description":{"zh-CN":"提供助手入口与助手页面路由。","en-US":"Provides the assistant entry tab and assistant page route."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.assistant-core/","permissions":[{"scope":"assistant.read","resources":["assistant"],"reason":"展示助手入口与助手页面"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{"tabs":[{"id":"assistant","path":"/assistant","title":{"zh-CN":"助手","en-US":"Assistant"},"group":{"zh-CN":"知识","en-US":"Knowledge"},"icon":"sparkles","order":5,"defaultVisible":false,"special":true,"public":true}],"routes":[]},"dependencies":{"plugins":[]}},{"id":"luminous.auth-core","name":{"zh-CN":"认证核心","en-US":"Auth core"},"description":{"zh-CN":"提供登录、注册与账号管理页面路由。","en-US":"Provides login, registration and account management routes."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.auth-core/","permissions":[{"scope":"ui.read","resources":["auth"],"reason":"提供登录、注册与账号管理页面路由。"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":["luminous.storage-core"]}},{"id":"luminous.onboarding-core","name":{"zh-CN":"引导核心","en-US":"Onboarding core"},"description":{"zh-CN":"提供首次启动引导页面路由。","en-US":"Provides the first-launch onboarding route."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.onboarding-core/","permissions":[{"scope":"ui.read","resources":["onboarding"],"reason":"提供首次启动引导页面路由。"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}},{"id":"luminous.shell-core","name":{"zh-CN":"外壳核心","en-US":"Shell core"},"description":{"zh-CN":"提供外壳导航编排页面路由。","en-US":"Provides the shell navigation customizer route."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.shell-core/","permissions":[{"scope":"ui.read","resources":["shell"],"reason":"提供外壳导航编排页面路由。"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}},{"id":"luminous.customizer-core","name":{"zh-CN":"编排核心","en-US":"Customizer core"},"description":{"zh-CN":"提供表面布局编排页面路由。","en-US":"Provides surface layout customizer routes."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.customizer-core/","permissions":[{"scope":"ui.read","resources":["customizer"],"reason":"提供表面布局编排页面路由。"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}},{"id":"luminous.settings-core","name":{"zh-CN":"设置核心","en-US":"Settings core"},"description":{"zh-CN":"提供设置主页面及各设置子页路由。","en-US":"Provides settings and its sub-pages routes."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.settings-core/","permissions":[{"scope":"ui.read","resources":["settings"],"reason":"提供设置主页面及各设置子页路由。"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}},{"id":"luminous.plugins-core","name":{"zh-CN":"插件管理核心","en-US":"Plugin manager core"},"description":{"zh-CN":"提供插件目录与设置页面路由。","en-US":"Provides the plugin directory and settings route."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.plugins-core/","permissions":[{"scope":"ui.read","resources":["plugins"],"reason":"提供插件目录与设置页面路由。"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}},{"id":"luminous.connectors-core","name":{"zh-CN":"连接器核心","en-US":"Connectors core"},"description":{"zh-CN":"提供连接器设置页面路由。","en-US":"Provides connector settings routes."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.connectors-core/","permissions":[{"scope":"ui.read","resources":["connectors"],"reason":"提供连接器设置页面路由。"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}},{"id":"luminous.skills-core","name":{"zh-CN":"技能核心","en-US":"Skills core"},"description":{"zh-CN":"提供技能设置页面路由。","en-US":"Provides skill settings routes."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.skills-core/","permissions":[{"scope":"ui.read","resources":["skills"],"reason":"提供技能设置页面路由。"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}},{"id":"luminous.runners-core","name":{"zh-CN":"运行器核心","en-US":"Runners core"},"description":{"zh-CN":"提供运行器设置页面路由。","en-US":"Provides runner settings routes."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.runners-core/","permissions":[{"scope":"ui.read","resources":["runners"],"reason":"提供运行器设置页面路由。"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}},{"id":"luminous.channels-core","name":{"zh-CN":"通道核心","en-US":"Channels core"},"description":{"zh-CN":"提供通道设置页面路由。","en-US":"Provides channel settings routes."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.channels-core/","permissions":[{"scope":"ui.read","resources":["channels"],"reason":"提供通道设置页面路由。"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}},{"id":"luminous.models-core","name":{"zh-CN":"模型核心","en-US":"Models core"},"description":{"zh-CN":"提供模型设置页面路由。","en-US":"Provides model settings routes."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.models-core/","permissions":[{"scope":"ui.read","resources":["models"],"reason":"提供模型设置页面路由。"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}},{"id":"luminous.notification-core","name":{"zh-CN":"通知核心","en-US":"Notifications core"},"description":{"zh-CN":"提供通知列表与详情页面路由。","en-US":"Provides notification list and detail routes."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.notification-core/","permissions":[{"scope":"ui.read","resources":["notifications"],"reason":"提供通知列表与详情页面路由。"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}},{"id":"luminous.legal-core","name":{"zh-CN":"法务核心","en-US":"Legal core"},"description":{"zh-CN":"提供法务文档页面路由。","en-US":"Provides legal document routes."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.legal-core/","permissions":[{"scope":"ui.read","resources":["legal"],"reason":"提供法务文档页面路由。"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}},{"id":"luminous.clinic-core","name":{"zh-CN":"诊所核心","en-US":"Clinic core"},"description":{"zh-CN":"提供共享诊所摘要公开页面路由。","en-US":"Provides the public shared clinic summary route."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.clinic-core/","permissions":[{"scope":"ui.read","resources":["clinic"],"reason":"提供共享诊所摘要公开页面路由。"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}},{"id":"luminous.search-core","name":{"zh-CN":"搜索核心","en-US":"Search core"},"description":{"zh-CN":"提供全局搜索页面路由。","en-US":"Provides global search routes."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.search-core/","permissions":[{"scope":"ui.read","resources":["search"],"reason":"提供全局搜索页面路由。"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}},{"id":"luminous.health-data-core","name":{"zh-CN":"健康数据核心","en-US":"Health data core"},"description":{"zh-CN":"提供健康数据同步页面路由。","en-US":"Provides health data sync routes."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.health-data-core/","permissions":[{"scope":"ui.read","resources":["health_data"],"reason":"提供健康数据同步页面路由。"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}},{"id":"luminous.storage-core","name":{"zh-CN":"本地存储核心","en-US":"Local storage core"},"description":{"zh-CN":"提供本地键值存储能力，供插件设置、布局缓存、导航与鉴权会话等模块使用。","en-US":"Provides local key-value storage for plugin settings, layout caches, navigation, and auth sessions."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.storage-core/","permissions":[{"scope":"storage.local","resources":["kv"],"reason":"读写本地键值存储"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}},{"id":"luminous.sync-core","name":{"zh-CN":"离线同步核心","en-US":"Offline sync core"},"description":{"zh-CN":"提供离线待同步队列的重放 worker 服务，负责联网重试与失败退避。","en-US":"Provides the offline pending-sync replay worker with connectivity retry and backoff."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.sync-core/","permissions":[{"scope":"sync.local","resources":["pending_sync"],"reason":"重放本地待同步队列"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":["luminous.storage-core"]}},{"id":"luminous.safety-core","name":{"zh-CN":"用药安全核心","en-US":"Safety core"},"description":{"zh-CN":"提供用药风险检查规则引擎仓库与安全页面路由，支持用药风险静态/智能评估。","en-US":"Provides the medication risk check engine repository and safety routes for static and AI-assisted risk assessment."},"publisher":"luminous","tier":"official","kind":"builtin","version":"1.0.0","minAppVersion":"0.1.0","pluginApi":"^1","path":"plugins/luminous.safety-core/","permissions":[{"scope":"safety.read","resources":["risk-check"],"reason":"读取与运行用药风险检查"}],"removable":true,"safetyCritical":false,"defaultEnabled":true,"network":{"allowedDomains":[]},"contributions":{},"dependencies":{"plugins":[]}}]''';

const Map<String, String> bundledLayoutJson = <String, String>{
  'plugins/luminous.today-focus-layout/layouts/today-focus.json': r'''{
  "schemaVersion": 1,
  "placements": [
    { "id": "auth.preview_banner", "size": "compact" },
    { "id": "daily.greeting", "size": "compact" },
    { "id": "suggestion.primary", "size": "compact" },
    { "id": "quick_action.strip", "size": "compact" }
  ]
}''',
  'plugins/luminous.medicine-focus-layout/layouts/medicine-focus.json': r'''{
  "schemaVersion": 1,
  "placements": [
    { "id": "drug_box.inventory", "size": "compact" },
    { "id": "dose.records", "size": "compact" },
    { "id": "dose.safety_engine", "size": "compact" }
  ]
}''',
  'plugins/luminous.review-event-lite/layouts/review-event-lite.json': r'''{
  "schemaVersion": 1,
  "placements": [
    { "id": "period.switch", "size": "compact" },
    { "id": "auth.preview_banner", "size": "compact" },
    { "id": "coverage.strip", "size": "compact" },
    { "id": "overview.noteworthy", "size": "compact" },
    { "id": "status.stale_banner", "size": "compact" },
    { "id": "event.header", "size": "compact" },
    { "id": "event.what_happened", "size": "compact" },
    { "id": "overview.key_changes", "size": "compact" },
    { "id": "overview.completed_actions", "size": "compact" },
    { "id": "overview.next_step", "size": "compact" }
  ]
}''',
  'plugins/luminous.record-quick-layout/layouts/record-quick.json': r'''{
  "schemaVersion": 1,
  "placements": [
    { "id": "calendar.strip", "size": "compact" },
    { "id": "quick_entry.daily", "size": "compact" },
    { "id": "timeline.daily", "size": "compact" }
  ]
}''',
  'plugins/luminous.today-core/layouts/default.json': r'''{
  "schemaVersion": 1,
  "placements": [
    {
      "id": "auth.preview_banner",
      "size": "compact"
    },
    {
      "id": "daily.greeting",
      "size": "compact"
    },
    {
      "id": "suggestion.primary",
      "size": "compact"
    },
    {
      "id": "suggestion.secondary",
      "size": "compact"
    },
    {
      "id": "summary.metrics",
      "size": "compact"
    },
    {
      "id": "health_event.active",
      "size": "compact"
    },
    {
      "id": "observation.metrics",
      "size": "compact"
    },
    {
      "id": "quick_action.strip",
      "size": "compact"
    }
  ]
}''',
  'plugins/luminous.record-core/layouts/default.json': r'''{
  "schemaVersion": 1,
  "placements": [
    {
      "id": "calendar.strip",
      "size": "compact"
    },
    {
      "id": "calendar.month",
      "size": "compact"
    },
    {
      "id": "quick_entry.daily",
      "size": "compact"
    },
    {
      "id": "trend.mini",
      "size": "compact"
    },
    {
      "id": "filter.types",
      "size": "compact"
    },
    {
      "id": "quick_entry.panel",
      "size": "compact"
    },
    {
      "id": "filter.panel",
      "size": "compact"
    },
    {
      "id": "timeline.daily",
      "size": "compact"
    }
  ]
}''',
  'plugins/luminous.medicine-core/layouts/default.json': r'''{
  "schemaVersion": 1,
  "placements": [
    {
      "id": "drug_box.inventory",
      "size": "compact"
    },
    {
      "id": "dose.records",
      "size": "compact"
    },
    {
      "id": "dose.safety_engine",
      "size": "compact"
    },
    {
      "id": "quick_action.medicine",
      "size": "compact"
    }
  ]
}''',
  'plugins/luminous.review-core/layouts/default.json': r'''{
  "schemaVersion": 1,
  "placements": [
    {
      "id": "period.switch",
      "size": "compact"
    },
    {
      "id": "auth.preview_banner",
      "size": "compact"
    },
    {
      "id": "coverage.strip",
      "size": "compact"
    },
    {
      "id": "overview.noteworthy",
      "size": "compact"
    },
    {
      "id": "overview.record_guide",
      "size": "compact"
    },
    {
      "id": "preview.no_event_note",
      "size": "compact"
    },
    {
      "id": "preview.overview",
      "size": "compact"
    },
    {
      "id": "status.stale_banner",
      "size": "compact"
    },
    {
      "id": "event.header",
      "size": "compact"
    },
    {
      "id": "event.what_happened",
      "size": "compact"
    },
    {
      "id": "overview.key_changes",
      "size": "compact"
    },
    {
      "id": "overview.completed_actions",
      "size": "compact"
    },
    {
      "id": "overview.next_step",
      "size": "compact"
    },
    {
      "id": "trend.single",
      "size": "compact"
    },
    {
      "id": "trend.multi",
      "size": "compact"
    },
    {
      "id": "history.review",
      "size": "compact"
    }
  ]
}''',
  'plugins/luminous.mine-core/layouts/default.json': r'''{
  "schemaVersion": 1,
  "placements": [
    {
      "id": "sync.banner",
      "size": "compact"
    },
    {
      "id": "account.hero",
      "size": "compact"
    },
    {
      "id": "profile.alerts",
      "size": "compact"
    },
    {
      "id": "archive.summary",
      "size": "compact"
    },
    {
      "id": "privacy.notice",
      "size": "compact"
    },
    {
      "id": "reminder.settings",
      "size": "compact"
    },
    {
      "id": "account.security",
      "size": "compact"
    }
  ]
}''',
};

const String bundledBundlesJson =
    r'''[{"schemaVersion":1,"id":"luminous.assistant","name":{"zh-CN":"助手层","en-US":"Assistant layer"},"description":{"zh-CN":"助手页面与模型配置插件。","en-US":"Assistant and model configuration plugins."},"entries":[{"pluginId":"luminous.assistant-core","enabled":true},{"pluginId":"luminous.models-core","enabled":true}]},{"schemaVersion":1,"id":"luminous.base","name":{"zh-CN":"基础层","en-US":"Base layer"},"description":{"zh-CN":"存储、同步、鉴权、外壳与设置等基础能力插件。","en-US":"Storage, sync, auth, shell and settings foundation plugins."},"entries":[{"pluginId":"luminous.auth-core","enabled":true},{"pluginId":"luminous.storage-core","enabled":true},{"pluginId":"luminous.sync-core","enabled":true},{"pluginId":"luminous.shell-core","enabled":true},{"pluginId":"luminous.customizer-core","enabled":true},{"pluginId":"luminous.settings-core","enabled":true},{"pluginId":"luminous.plugins-core","enabled":true},{"pluginId":"luminous.legal-core","enabled":true},{"pluginId":"luminous.onboarding-core","enabled":true},{"pluginId":"luminous.safety-core","enabled":true},{"pluginId":"luminous.health-data-core","enabled":true},{"pluginId":"luminous.connectors-core","enabled":true},{"pluginId":"luminous.skills-core","enabled":true},{"pluginId":"luminous.runners-core","enabled":true},{"pluginId":"luminous.channels-core","enabled":true},{"pluginId":"luminous.notification-core","enabled":true},{"pluginId":"luminous.search-core","enabled":true},{"pluginId":"luminous.clinic-core","enabled":true},{"pluginId":"luminous.ocr","enabled":true},{"pluginId":"luminous.lifestyle-rules","enabled":true}]},{"schemaVersion":1,"id":"luminous.surfaces","name":{"zh-CN":"表面层","en-US":"Surfaces layer"},"description":{"zh-CN":"今日、记录、用药、回顾与我的五个核心表面插件。","en-US":"Today, Record, Medicine, Review and Mine surface plugins."},"entries":[{"pluginId":"luminous.today-core","enabled":true},{"pluginId":"luminous.record-core","enabled":true},{"pluginId":"luminous.medicine-core","enabled":true},{"pluginId":"luminous.review-core","enabled":true},{"pluginId":"luminous.mine-core","enabled":true}]}]''';

const String bundledProfilesJson =
    r'''[{"schemaVersion":1,"id":"default","name":{"zh-CN":"默认组合","en-US":"Default composition"},"description":{"zh-CN":"完整默认 profile：基础层 + 表面层 + 助手层。","en-US":"Full default profile: base + surfaces + assistant."},"bundles":["luminous.base","luminous.surfaces","luminous.assistant"],"patches":[]},{"schemaVersion":1,"id":"minimal","name":{"zh-CN":"精简组合","en-US":"Minimal composition"},"description":{"zh-CN":"基础层 + 表面层，并通过 patch 关闭 OCR、生活方式规则与搜索。","en-US":"Base + surfaces with OCR, lifestyle rules and search disabled via patches."},"bundles":["luminous.base","luminous.surfaces"],"patches":[{"pluginId":"luminous.ocr","enabled":false},{"pluginId":"luminous.lifestyle-rules","enabled":false},{"pluginId":"luminous.search-core","enabled":false}]}]''';
