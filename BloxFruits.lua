-- BF ONEFILE: all existing modules included; no external files or downloads.
-- Names and string literals preserved; only whitespace/comments compacted.
local function __bf_string(value)local ok,text=pcall(tostring,value)return ok and text or"Unprintable error; inspect executor output"end local function __bf_notice(message,callback
)local ok,reason=pcall(function()local payload={Title="BF Toolkit 0.5.5",Text=__bf_string(message),Duration=20}if callback then payload.Button1,payload.Button2,payload.Callback="MO MENU"
,"DOI UI",callback end game:GetService("StarterGui"):SetCore("SendNotification",payload)end)if not ok and type(warn)=="function"then pcall(warn,"[BF-NOTICE] "..__bf_string(reason)
)end return ok end __bf_notice("1/3 START: File chinh da vao Lua.")local __modules,__cache={},{}local function __require(id)if __cache[id]==nil then assert(__modules[id],"Missing module: "
..id)__cache[id]=__modules[id]()end return __cache[id]end __modules["Entry"]=function()local Environment=__require("platform/Environment")local ClientReady=__require("platform/ClientReady"
)local BootReport=__require("platform/BootReport")local Entry={}function Entry.run(notice)notice=notice or function()return false end local env=Environment.resolve(function()
return getfenv()end,getgenv,{readfile=readfile,writefile=writefile,isfile=isfile,setclipboard=setclipboard,identifyexecutor=identifyexecutor,gethui=gethui,BF_TOOLKIT_ADAPTER=
BF_TOOLKIT_ADAPTER,BF_TOOLKIT_INSTANCE=BF_TOOLKIT_INSTANCE,})local function log(text)if type(warn)=="function"then pcall(warn,text)elseif type(print)=="function"then pcall(print,
text)end end local prior=env.BF_TOOLKIT_BOOTING if type(prior)=="table"and type(prior.at)=="number"and os.clock()-prior.at<25 then log("[BF-BOOT-BUSY] Startup already running; wait up to 20 seconds"
)notice("DANG KHOI DONG: cho toi da 20 giay, khong Execute lien tuc.")return nil,"Startup already running"end local token={at=os.clock()}env.BF_TOOLKIT_BOOTING=token if type(env.
BF_TOOLKIT_BOOT_REPORT)=="table"then pcall(function()env.BF_TOOLKIT_BOOT_REPORT:destroy()end)env.BF_TOOLKIT_BOOT_REPORT=nil end local stage,history="entry",{"entry"}local function
progress(value)stage=value table.insert(history,value)log("[BF-BOOT] "..value)end local ok,result=xpcall(function()progress("runtime")local runtime={now=os.clock,wait=task and
task.wait,defer=task and task.defer,cancel=task and task.cancel}local ready=ClientReady.await(game,runtime,progress,20)notice("2/3 CLIENT: Roblox san sang, dang tao menu.")
progress("modules")local app=__require("Main").start(env,ready,progress)progress("ready")return app end,function(reason)local text=tostring(reason)if debug and type(debug.
traceback)=="function"then local traced,stack=pcall(debug.traceback,text,2)if traced then return stack end end return text end)if env.BF_TOOLKIT_BOOTING==token then env.
BF_TOOLKIT_BOOTING=nil end if ok then env.BF_TOOLKIT_LAST_ERROR=nil env.BF_TOOLKIT_BOOT_LOG={version="0.2.2",state="ready",stages=history,guiHost=result.ui.host.label,
visibilityVerified=false}local callback local installed,failure=pcall(function()local ownedCallback=Instance.new("BindableFunction")callback=ownedCallback result.scope:add(
function()ownedCallback:Destroy()end)callback.OnInvoke=function(button)if result.destroyed then return end local moved,root=result.ui:recover(button=="DOI UI")notice((moved and"UI: "
or"KHONG DOI DUOC UI: ")..root..". Thu nho editor Delta de xem menu.",callback)env.BF_TOOLKIT_BOOT_LOG.guiHost=result.ui.host.label end end)if not installed then log("[BF-RECOVERY] "
..tostring(failure));callback=nil end notice("3/3 MENU CREATED: "..result.ui.host.label..". Thu nho editor Delta; chua thay thi bam DOI UI.",callback)return result end local
message="BF Toolkit 0.2.2\nStage: "..stage.."\n"..tostring(result).."\nCopy this error and report your device/executor. No automation was enabled."env.BF_TOOLKIT_LAST_ERROR=
message env.BF_TOOLKIT_BOOT_LOG={version="0.2.2",state="error",stages=history,error=message}log(message)notice("LOI ["..stage.."]: "..(tostring(result):match("[^\r\n]+")or
tostring(result)))local shown,report,showError=pcall(BootReport.show,env,message)if shown and report then env.BF_TOOLKIT_BOOT_REPORT=report else log("[BF-REPORT] "..tostring(shown
and showError or report))end return nil,message end return Entry end __modules["Main"]=function()local Scope=__require("core/Scope")local Config=__require("core/Config")local
Budget=__require("core/Budget")local Adapter=__require("core/Adapter")local Gateway=__require("core/Gateway")local Scheduler=__require("core/Scheduler")local Capabilities=
__require("platform/Capabilities")local Storage=__require("platform/Storage")local Effects=__require("platform/Effects")local Movement=__require("movement/Movement")local Combat=
__require("combat/Combat")local Farm=__require("features/Farm")local Hunts=__require("features/Hunts")local Race=__require("features/Race")local Expeditions=__require("features/Expeditions"
)local Fruit=__require("features/Fruit")local Stats=__require("features/Stats")local Travel=__require("features/Travel")local SeaUnlock=__require("features/SeaUnlock")local Window
=__require("ui/Window")local Pages=__require("ui/Pages")local EvidenceStore=__require("evidence/Store")local Recorder=__require("evidence/Recorder")local ClientReady=__require("platform/ClientReady"
)local BloxAdapter=__require("game/BloxAdapter")local Main={}function Main.start(env,ready,progress)progress=progress or function()end local runtime={now=os.clock,defer=task.defer
,wait=task.wait,cancel=task.cancel}ready=ready or ClientReady.await(game,runtime,progress,20)runtime=ready.runtime if env.BF_TOOLKIT_INSTANCE and type(env.BF_TOOLKIT_INSTANCE.
destroy)=="function"then env.BF_TOOLKIT_INSTANCE:destroy()end progress("services")local player,playerGui=ready.player,ready.playerGui local app={env=env,runtime=runtime,player=
player,playerGui=playerGui,http=game:GetService("HttpService"),input=game:GetService("UserInputService"),scope=Scope.new(),config=Config.new(),destroyed=false}function app:destroy(
)if self.destroyed then return end self.destroyed=true if self.scheduler then pcall(function()self.scheduler:destroy()end)end if self.effects then pcall(function()self.effects:
destroy()end)end self.scope:close()if self.ui then pcall(function()self.ui:destroy()end)end if self.env.BF_TOOLKIT_INSTANCE==self then self.env.BF_TOOLKIT_INSTANCE=nil end end
local success,result=pcall(function()progress("features")app.capabilities=Capabilities.detect(env,app.input)local connected,bridge=pcall(BloxAdapter.new,app)if connected then app.
live=bridge else app.connectionError=tostring(bridge)end app.adapter=Adapter.new(env.BF_TOOLKIT_ADAPTER or(app.live and app.live.definition),game.PlaceId)app.budget=Budget.new(app
.config)app.gateway=Gateway.new(runtime,app.adapter,app.budget)app.scheduler=Scheduler.new(runtime,app.gateway,function(job)if app.ui and(job.id=="farm"or job.id=="seaUnlock"or
job.id=="connect"or job.id=="questDiagnostic")and(job.state=="error"or(job.state=="waiting"and not job.enabled))then app.ui.selected=job.id=="connect"and"Overview"or"farm"app.ui:
setHidden(false)app.ui:notify(job.reason)end end)app.evidence=EvidenceStore.new()app.recorder=Recorder.new(game,player,runtime.now)app.scheduler:register("capture",{requires={},
timeout=15,run=function(ctx)local request=assert(ctx.memory.captureRequest,"Thiếu yêu cầu chụp")ctx:status("Đọc dữ liệu",request.label,"","Không gọi remote")local frame=app.
recorder:capture(ctx,request.options)ctx:check()local captureId=app.evidence:put(request.label,frame)app.notify("Đã lưu snapshot "..request.label.." #"..captureId..": "..frame.
nodes.." đối tượng")return{state="completed",done=true,reason="Đã chụp "..frame.nodes.." đối tượng; chưa xác minh automation"}end})function app:beginCapture(label,options)local
job=self.scheduler.jobs.capture if job.enabled then return false,"Đang có yêu cầu chụp; hãy chờ hoặc Dừng tất cả"end job.memory.captureRequest={label=label,options=options or{}}
return self.scheduler:enable("capture")end app.storage=Storage.new(env,app.http,app.config)app.effects=Effects.new({game:GetService("Workspace"),game:GetService("Lighting")},
runtime)app.movement=Movement.new(player,game:GetService("PathfindingService"),app.config,runtime)app.combat=Combat.new(app)app.notify=function(message)if app.ui then app.ui:
notify(message)end end app.scheduler:register("connect",{requires={},timeout=20,run=function(ctx)assert(app.live,app.connectionError or"Không có kết nối game")local message=app.
live:connect(ctx)app.notify(message)if app.ui then app.ui:render()end return{state="completed",done=true,reason=message}end})app.scheduler:register("inventory",{requires={"inventory.inspect"
},timeout=15,run=function(ctx)local items=ctx:call("inventory.inspect",{})local count=0 for _ in pairs(items)do count+=1 end app.notify("Đã đọc "..count.." mục từ inventory")if
app.ui then app.ui:render()end return{state="completed",done=true,reason="Đã đọc inventory thực"}end})app.scheduler:register("questDiagnostic",{requires={},timeout=30,run=function(
ctx)assert(app.live and app.live.questUI,"Chưa có bộ đọc nhiệm vụ")ctx:status("Kiểm tra khung nhiệm vụ","PlayerGui","","Chỉ đọc; không gửi nhận quest")local report=app.live.
questUI:diagnose(ctx)ctx:check()app.questDiagnostic=report if app.showQuestReport then app.showQuestReport(report)end return{state="completed",done=true,reason="Đã đọc GUI; báo cáo chứa ứng viên cần đối chiếu"
}end,stop=function()if app.live and app.live.releaseQuestObserver then app.live:releaseQuestObserver()end end})function app:setConfig(key,value)local ok,reason=self.config:set(key
,value)if not ok then self.notify(reason)end return ok,reason end app.config.changed=function(key)if key=="*"or not string.match(key,"^settings%.")then app.scheduler:stopAll("Cấu hình tác vụ đã thay đổi; bật lại khi sẵn sàng"
)end if key=="settings.lowEffects"or key=="*"then app.effects:set(app.config:get("settings.lowEffects"))end end app.scheduler:register("farm",Farm.definition(app))app.scheduler:
register("seaUnlock",SeaUnlock.definition(app))for _,kind in ipairs({"combat","boss","materials"})do app.scheduler:register(kind,Hunts.definition(app,kind))end app.scheduler:
register("race",Race.definition(app))for _,kind in ipairs({"raid","events"})do app.scheduler:register(kind,Expeditions.definition(app,kind))end app.scheduler:register("fruit",
Fruit.definition(app))app.scheduler:register("stats",Stats.definition(app))app.scheduler:register("travel",Travel.definition(app))progress("window")app.ui=Window.new(app)progress("pages"
)Pages.mount(app,app.ui)progress("events")local uiAt=0 app.scope:connect(ready.runService.Heartbeat,function()app.scheduler:tick()if runtime.now()-uiAt>=0.2 then app.ui:update();
uiAt=runtime.now()end end)app.scope:connect(player.CharacterRemoving,function()app.scheduler:respawn()app.notify("Đã hủy điều khiển cũ; chờ hồi sinh và đọc lại trạng thái. Lệnh chưa rõ kết quả vẫn bị khóa."
)end)local bootPlace=game.PlaceId app.scope:connect(game:GetPropertyChangedSignal("PlaceId"),function()if game.PlaceId~=bootPlace then app.scheduler:stopAll("PlaceId thay đổi; cần nạp adapter đúng Sea"
)end end)app.ui:update()env.BF_TOOLKIT_INSTANCE=app if not env.BF_TOOLKIT_ADAPTER and app.live and app.live.definition then app.scheduler:enable("connect")end return app end)if
not success then app:destroy();error("BF Toolkit không khởi động: "..tostring(result))end return result end return Main end __modules["combat/AttackInput"]=function()local Input={
}Input.__index=Input function Input.new(app)local self=setmetatable({app=app,available=false},Input)local ok,service=pcall(function()local vu=game:GetService("VirtualUser")assert(
type(vu.CaptureController)=="function"and type(vu.Button1Down)=="function"and type(vu.Button1Up)=="function","Thiếu API VirtualUser")return vu end)self.available=ok if ok then
self.service=service else self.reason=tostring(service)end local managerOk,manager=pcall(function()local value=game:GetService("VirtualInputManager")assert(type(value.
SendMouseButtonEvent)=="function","Thiếu SendMouseButtonEvent")return value end)self.managerAvailable=managerOk if managerOk then self.manager=manager else self.managerReason=
tostring(manager)end return self end function Input:modes()local modes={"Tool"}if self.available then table.insert(modes,"VirtualUser")end if self.managerAvailable then table.
insert(modes,"VirtualInputManager")end return modes end function Input:pulse(ctx,tool,mode)ctx:check()if mode=="Tool"then ctx.scope:add(function()pcall(function()tool:Deactivate()
end)end)tool:Activate();ctx:sleep(0.08);tool:Deactivate()return end local managerMode=mode=="VirtualInputManager"assert(managerMode and self.managerAvailable or(mode=="VirtualUser"
and self.available),"Executor không hỗ trợ "..tostring(mode)..": "..tostring(managerMode and self.managerReason or self.reason))local app=self.app assert(not app.input or not app.
input:GetFocusedTextBox(),"Đang nhập văn bản; dừng phát input chiến đấu")assert(not app.ui or(app.ui.hidden and not app.ui.modal),"Thu nhỏ menu và đóng hộp thoại trước khi dùng input chuột"
)local camera=game:GetService("Workspace").CurrentCamera assert(camera and camera.ViewportSize.X>0,"Camera chưa sẵn sàng cho input")local position=Vector2.new(math.floor(camera.
ViewportSize.X/2),math.floor(camera.ViewportSize.Y/2))local view,vu,held=camera.CFrame,self.service,false local function send(down)if managerMode then self.manager:
SendMouseButtonEvent(position.X,position.Y,0,down,game,1)elseif down then vu:Button1Down(position,view)else vu:Button1Up(position,view)end end local function release()if held then
local ok=pcall(send,false)if ok then held=false end end end ctx.scope:add(release)if not managerMode then vu:CaptureController()end ctx:check();held=true send(true)ctx:sleep(0.08)
release()assert(not held,"Không nhả được input; đã dừng tác vụ")end return Input end __modules["combat/Combat"]=function()local Common=__require("features/Common")local Combat={}
Combat.__index=Combat Combat.requires={"target.inspect","combat.resolve","combat.attack","combat.approach"}function Combat.new(app)return setmetatable({app=app,nextSkill={}},
Combat)end function Combat:equip(name)local player=self.app.player local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")if not humanoid or
humanoid.Health<=0 then return false,"Chờ hồi sinh"end local backpack=player:FindFirstChildOfClass("Backpack")local found local containers={player.Character}if backpack then table
.insert(containers,backpack)end for _,parent in ipairs(containers)do for _,child in ipairs(parent:GetChildren())do if child:IsA("Tool")and child.Name==name then found=child;break
end end if found then break end end if not found then return false,"Thiếu Tool: "..tostring(name)end if found.Parent~=player.Character then humanoid:EquipTool(found)end return
found.Parent==player.Character,"Tool chưa được trang bị"end function Combat:engage(ctx,targetId)local app=self.app local target=ctx:call("target.inspect",{id=targetId})if not
target.exists then return Common.wait("Mất mục tiêu; sẽ chọn lại",2)end assert(target.isNPC==true,"Mục tiêu chưa được xác nhận là NPC PvE")if target.alive==false then return
Common.cycle("Đã đọc xác nhận mục tiêu hết HP",1)end assert(type(target.health)=="number"and type(target.maxHealth)=="number"and target.maxHealth>0,"Thiếu HP mục tiêu")local
category=app.config:get("combat.mastery")local finishing=app.config:get("combat.trainMastery")==true and target.health/target.maxHealth*100<=app.config:get("combat.finishAt")local
resolved=ctx:call("combat.resolve",{weapon=app.config:get("combat.weapon"),category=category,finishing=finishing})if resolved.ready~=true then return Common.wait(resolved.reason
or"Vũ khí/mastery chưa sẵn sàng")end assert(type(resolved.tool)=="string","Adapter không trả tên Tool chính xác")local equipped,reason=self:equip(resolved.tool)if not equipped
then return Common.wait(reason)end ctx:status("Chiến đấu",target.label or tostring(targetId),tostring(target.health).."/"..tostring(target.maxHealth),"Đang tiếp cận")local
approach=ctx:call("combat.approach",{target=targetId})if approach.inRange~=true then return Common.wait(approach.reason or"Chưa vào tầm chiến đấu",1,approach.progressed==true)end
local attack=ctx:call("combat.attack",{target=targetId,tool=resolved.tool,category=category})if type(attack)=="table"and attack.accepted~=true and attack.retryable==true then
return Common.wait(attack.reason or"Mục tiêu thay đổi; sẽ chọn lại",1)end assert(type(attack)=="table"and attack.accepted==true,type(attack)=="table"and attack.reason or"Đòn đánh không có xác nhận accepted"
)if app.config:get("combat.skills")then local skills=ctx:call("combat.skills",{tool=resolved.tool,target=targetId})local chosen={}for key in string.gmatch(string.upper(app.config:
get("combat.skillKeys")),"[%w]+")do chosen[key]=true end for _,skill in ipairs(skills)do local skillId=resolved.tool..":"..tostring(skill.id)if chosen[skill.key]and skill.unlocked
==true and skill.ready==true and type(skill.cooldown)=="number"and skill.cooldown>=0 and app.runtime.now()>=(self.nextSkill[skillId]or 0)then self.nextSkill[skillId]=app.runtime.
now()+math.max(skill.cooldown,0.5)Common.action(ctx,"combat.cast",{target=targetId,tool=resolved.tool,skill=skill.id})break end end end ctx:sleep(app.config:get("combat.interval")
)local after=ctx:call("target.inspect",{id=targetId})if after.exists and after.alive==false then return Common.cycle("Đã xác nhận mục tiêu bị hạ",1)end if not after.exists then
return Common.wait("Mục tiêu biến mất; chờ tiến độ nhiệm vụ xác nhận",1)end return Common.wait("Đang chiến đấu; chưa xác nhận hoàn thành",0.5,type(after.health)=="number"and after
.health<target.health)end return Combat end __modules["core/Adapter"]=function()local Adapter={}Adapter.__index=Adapter local modes={["quest.bootstrap"]="write",["quest.active"]="read"
,["seaUnlock.inspect"]="read",["seaUnlock.action"]="write",["target.search"]="write",["inventory.inspect"]="read",["quest.approach"]="write",["fruit.approach"]="write",["player.snapshot"
]="read",["quest.inspect"]="read",["quest.accept"]="write",["quest.claim"]="write",["target.select"]="read",["target.inspect"]="read",["combat.resolve"]="read",["combat.attack"]="write"
,["combat.approach"]="write",["combat.skills"]="read",["combat.cast"]="write",["hunt.inspect"]="read",["hunt.acceptQuest"]="write",["race.inspect"]="read",["race.step"]="write",["race.purchase"
]="spend",["raid.inspect"]="read",["raid.step"]="write",["raid.purchase"]="spend",["raid.awakening"]="read",["raid.awaken"]="spend",["event.inspect"]="read",["event.step"]="write"
,["event.purchase"]="spend",["fruit.scan"]="read",["fruit.inspect"]="read",["fruit.pickup"]="write",["fruit.store"]="write",["stats.inspect"]="read",["stats.allocate"]="spend",["travel.inspect"
]="read",["travel.arrived"]="read",["travel.transition"]="write",}Adapter.modes=modes function Adapter.new(definition,placeId)local self=setmetatable({methods={},catalog={},reason
="Chưa có adapter Blox Fruits xác thực"},Adapter)if definition==nil then return self end if type(definition)~="table"or definition.version~=1 or type(definition.methods)~="table"
or type(definition.places)~="table"or not table.find({1,2,3},definition.places[placeId])then self.reason="Adapter sai version hoặc chưa xác nhận PlaceId hiện tại"return self end
if type(definition.evidence)~="string"or#definition.evidence<8 then self.reason="Adapter thiếu nguồn dữ liệu kiểm chứng"return self end self.catalog=definition.catalog or{}self.
sea=definition.places[placeId]for name,method in pairs(definition.methods)do if type(name)=="string"and type(method)=="table"and type(method.run)=="function"and type(method.
evidence)=="string"and#method.evidence>=8 and modes[name]==method.mode then self.methods[name]=method end end self.reason="Adapter đã được khai báo; chưa đồng nghĩa đã kiểm thử trong game"
return self end function Adapter:check(names)local missing={}for _,name in ipairs(names)do if not self.methods[name]then table.insert(missing,name)end end if#missing>0 then return
false,"Thiếu dữ liệu/API: "..table.concat(missing,", ")end return true end function Adapter:options(catalogName)local result={}for _,item in ipairs(self.catalog[catalogName]or{})
do if type(item.id)=="string"then table.insert(result,{value=item.id,label=item.label or item.id})end end return result end return Adapter end __modules["core/Budget"]=function()
local Budget={}Budget.__index=Budget function Budget.new(config)return setmetatable({config=config,reserved={},uncertain=false},Budget)end function Budget:reserve(category,costs)
if self.uncertain then return false,"Có lệnh chưa rõ kết quả; cần đối soát inventory trước"end if self.config:get("spend."..tostring(category))~=true then return false,"Chưa bật quyền tiêu tài nguyên: "
..tostring(category)end if type(costs)~="table"or next(costs)==nil then return false,"Thiếu báo giá tài nguyên"end for currency,amount in pairs(costs)do local cap=self.config:get("budget."
..tostring(currency))if type(amount)~="number"or amount~=amount or amount<0 or amount%1~=0 or type(cap)~="number"then return false,"Báo giá/đơn vị tài nguyên không hợp lệ"end if(
self.reserved[currency]or 0)+amount>cap then return false,"Vượt ngân sách phiên: "..currency end end for currency,amount in pairs(costs)do self.reserved[currency]=(self.reserved[
currency]or 0)+amount end return true end return Budget end __modules["core/Config"]=function()local Config={}Config.__index=Config Config.VERSION=1 Config.schema={["farm.sea"]={
default="Auto",choices={"Auto","1","2","3"}},["farm.quickStart"]={default=true},["farm.unlockSeas"]={default=false},["combat.weapon"]={default="",kind="string"},["combat.input"]={
default="Auto",choices={"Auto","Tool","VirtualUser","VirtualInputManager"}},["combat.enemy"]={default="",kind="string"},["combat.range"]={default=5,min=3,max=12,integer=true},["combat.mastery"
]={default="melee",choices={"melee","sword","gun","fruit"}},["combat.trainMastery"]={default=false},["combat.finishAt"]={default=25,min=1,max=100},["combat.interval"]={default=0.8
,min=0.4,max=5},["combat.skills"]={default=false},["combat.skillKeys"]={default="Z,X,C",kind="string"},["boss.target"]={default="",kind="string"},["boss.quest"]={default=false},["materials.target"
]={default="",kind="string"},["materials.count"]={default=10,min=1,max=10000,integer=true},["materials.noDropTimeout"]={default=600,min=60,max=3600,integer=true},["race.version"]={
default="V3",choices={"V3","V2","V4"}},["raid.target"]={default="",kind="string"},["raid.range"]={default=200,min=30,max=600,integer=true},["raid.awaken"]={default=false},["events.target"
]={default="",kind="string"},["events.range"]={default=300,min=30,max=1000,integer=true},["fruit.pickup"]={default=false},["fruit.store"]={default=false},["stats.melee"]={default=
1,min=0,max=10,integer=true},["stats.defense"]={default=1,min=0,max=10,integer=true},["stats.sword"]={default=0,min=0,max=10,integer=true},["stats.gun"]={default=0,min=0,max=10,
integer=true},["stats.fruit"]={default=1,min=0,max=10,integer=true},["stats.batch"]={default=3,min=1,max=30,integer=true},["travel.target"]={default="",kind="string"},["travel.mode"
]={default="Walk",choices={"Walk","Tween"}},["travel.speed"]={default=80,min=20,max=150,integer=true},["stats.cap"]={default=0,min=0,max=100000,integer=true},["travel.timeout"]={
default=40,min=5,max=90,integer=true},["settings.lowEffects"]={default=false},["settings.hotkey"]={default="RightControl",choices={"RightControl","LeftAlt","F8"}},["spend.purchase"
]={default=false,session=true},["spend.awakening"]={default=false,session=true},["spend.race"]={default=false,session=true},["spend.stats"]={default=false,session=true},["budget.Beli"
]={default=0,min=0,max=100000000,integer=true},["budget.Fragments"]={default=0,min=0,max=1000000,integer=true},["budget.Points"]={default=0,min=0,max=10000,integer=true},}local
function validate(spec,value)if spec.choices then return table.find(spec.choices,value)~=nil elseif type(spec.default)=="boolean"then return type(value)=="boolean"elseif spec.kind
=="string"then return type(value)=="string"and#value<=128 else return type(value)=="number"and value==value and value>-math.huge and value<math.huge and value>=spec.min and value
<=spec.max and(not spec.integer or value%1==0)end end function Config.new()local values={}for key,spec in pairs(Config.schema)do values[key]=spec.default end return setmetatable({
values=values,changed=nil},Config)end function Config:get(key)return self.values[key]end function Config:set(key,value)local spec=Config.schema[key]if not spec or not validate(
spec,value)then return false,"Giá trị cấu hình không hợp lệ: "..tostring(key)end self.values[key]=value if self.changed then self.changed(key,value)end return true end function
Config:export()local values={}for key,value in pairs(self.values)do if not Config.schema[key].session then values[key]=value end end return{version=Config.VERSION,values=values}
end function Config:import(data)if type(data)~="table"or data.version~=Config.VERSION or type(data.values)~="table"then return false,"Sai schema/version cấu hình"end for key,value
in pairs(data.values)do local spec=Config.schema[key]if not spec or not validate(spec,value)then return false,"Sai cấu hình: "..tostring(key)end end for key,spec in pairs(Config.
schema)do local value=data.values[key]if spec.session then value=false end if value==nil then value=spec.default end self.values[key]=value end if self.changed then self.changed("*"
,nil)end return true end return Config end __modules["core/Gateway"]=function()local Gateway={}Gateway.__index=Gateway function Gateway.new(runtime,adapter,budget)return
setmetatable({runtime=runtime,adapter=adapter,budget=budget,nextAt={},globalAt=0,uncertain=false,audit={}},Gateway)end function Gateway:record(name,state)table.insert(self.audit,{
at=self.runtime.now(),name=name,state=state})if#self.audit>100 then table.remove(self.audit,1)end end function Gateway:invoke(ctx,name,payload)ctx:check()local method=self.adapter
.methods[name]assert(method,"Thiếu dữ liệu/API: "..name)local transactional=method.mode=="spend"or(method.mode~="read"and method.localControl~=true)if method.mode~="read"and self.
uncertain then error("Khóa ghi: kết quả lệnh trước chưa rõ; cần đối soát")end local tries=method.mode=="read"and 2 or 1 for attempt=1,tries do local delay=math.max(self.nextAt[
name]or 0,self.globalAt)-self.runtime.now()if delay>0 then ctx:sleep(delay,"Giới hạn tần suất: "..name)end ctx:check()local quote if method.mode=="spend"then assert(type(method.
quote)=="function","Thiếu hàm báo giá: "..name)quote=method.quote(payload)assert(type(quote)=="table","Báo giá rỗng")local categories={["race.purchase"]="race",["raid.awaken"]="awakening"
,["raid.purchase"]="purchase",["event.purchase"]="purchase",["stats.allocate"]="stats"}if categories[name]then assert(quote.category==categories[name],"Sai nhóm quyền chi tiêu: "
..name)end if name=="stats.allocate"then assert(type(quote.costs)=="table"and quote.costs.Points==payload.points,"Báo giá Points không khớp số phân bổ")end local ok,reason=self.
budget:reserve(quote.category,quote.costs)assert(ok,reason)end local now=self.runtime.now()self.nextAt[name]=now+math.max(0.4,tonumber(method.interval)or 1)self.globalAt=now+0.35
local finished,packed,dispatched=false,nil,false local thread=self.runtime.defer(function()if ctx.cancelled then return end dispatched=true packed=table.pack(pcall(method.run,
payload,ctx))finished=true end)local live=true local function cancelRequest()if not live then return end live=false if not finished then pcall(self.runtime.cancel,thread)if
dispatched and transactional then self.uncertain=true self.budget.uncertain=true self:record(name,"uncertain")end end end ctx.scope:add(cancelRequest)local deadline=now+math.clamp(
tonumber(method.timeout)or 8,1,15)while not finished and self.runtime.now()<deadline do ctx:sleep(0.05)end if not finished then cancelRequest()self:record(name,"timeout")if
attempt==tries then error("Timeout API: "..name..(self.uncertain and" (kết quả chưa rõ)"or""))end else live=false ctx:check()if packed[1]and packed[2]~=nil then self:record(name,"returned"
)return packed[2]end self:record(name,"error")if transactional then self.uncertain=true self.budget.uncertain=true end if attempt==tries then error("API "..name..": "..tostring(
packed[2]))end end ctx:sleep(0.5*attempt,"Thử đọc lại "..name.." (tối đa 2 lần)")end error("Không có kết quả: "..name)end return Gateway end __modules["core/Scheduler"]=function()
local Scope=__require("core/Scope")local Scheduler={}Scheduler.__index=Scheduler function Scheduler.new(runtime,gateway,onChange)return setmetatable({runtime=runtime,gateway=
gateway,jobs={},order={},serial=0,active=nil,changed=onChange or function()end,destroyed=false,history={}},Scheduler)end function Scheduler:notify(job)local key=job.state..":"..
job.reason..":"..job.stage if key~=job.lastEvent then job.lastEvent=key table.insert(self.history,{time=self.runtime.now(),id=job.id,state=job.state,reason=job.reason,stage=job.
stage,target=job.target,progress=job.progress})if#self.history>40 then table.remove(self.history,1)end end if job.state=="error"or(job.state=="waiting"and not job.enabled)then
self.lastIssue=job.id end if self.lastIssue==job.id and(job.state=="starting"or job.state=="completed")then self.lastIssue=nil end pcall(self.changed,job)end function Scheduler:
register(id,definition)assert(not self.jobs[id],"Duplicate job: "..id)self.jobs[id]={id=id,definition=definition,enabled=false,state="idle",reason="Chưa bật",target="",progress=""
,stage="",memory={},due=0,sequence=0}table.insert(self.order,id)end function Scheduler:enable(id)assert(not self.destroyed,"Scheduler destroyed")local job=assert(self.jobs[id],"Unknown job"
)if job.enabled then return true end local ok,reason=self.gateway.adapter:check(job.definition.requires or{})if ok and job.definition.available then ok,reason=job.definition.
available()end if not ok then job.state,job.reason="waiting",reason self:notify(job)return false,reason end self.serial+=1 job.enabled,job.state,job.reason=true,"starting","Đang xếp hàng"
job.sequence,job.due,job.waitSince=self.serial,self.runtime.now(),nil self:notify(job)return true end function Scheduler:disable(id,reason)local job=self.jobs[id]if not job then
return end job.enabled=false if self.active and self.active.job==job then local active=self.active active.ctx.cancelled=true active.ctx.scope:close()if active.thread then pcall(
self.runtime.cancel,active.thread)end self.active=nil end job.state,job.reason="cancelled",reason or"Người dùng dừng"if job.definition.stop then pcall(job.definition.stop)end self
:notify(job)end function Scheduler:stopAll(reason)for _,id in ipairs(self.order)do if self.jobs[id].enabled then self:disable(id,reason or"Dừng tất cả")end end end function
Scheduler:respawn()if self.destroyed then return end if self.active then local job=self.active.job self:disable(job.id,"Nhân vật mất; chờ hồi sinh")job.enabled=true end for _,id
in ipairs(self.order)do local job=self.jobs[id]if job.enabled then self.serial+=1 job.state,job.reason,job.waitSince="waiting","Nhân vật mất; chờ hồi sinh",nil job.due,job.
sequence=self.runtime.now()+3,self.serial self:notify(job)end end end function Scheduler:tick()if self.destroyed then return end if self.active then if self.runtime.now()>=self.
active.ctx.deadline then local job=self.active.job self:disable(job.id,"Quá thời hạn tác vụ; đã hủy")job.state="error"self:notify(job)end return end local chosen for _,id in
ipairs(self.order)do local job=self.jobs[id]if job.enabled and job.due<=self.runtime.now()and(not chosen or job.sequence<chosen.sequence)then chosen=job end end if not chosen then
return end local job=chosen local scheduler=self local ctx={scope=Scope.new(),cancelled=false,deadline=self.runtime.now()+(job.definition.timeout or 100),memory=job.memory}
function ctx:check()assert(not self.cancelled and job.enabled and not scheduler.destroyed,"Tác vụ đã hủy")assert(scheduler.runtime.now()<self.deadline,"Quá thời hạn tác vụ")end
function ctx:status(stage,target,progress,reason)self:check()job.stage,job.target,job.progress=stage or"",target or"",progress or""job.reason=reason or"Đang xử lý"scheduler:notify(
job)end function ctx:sleep(seconds,reason)self:check()if reason then job.reason=reason;scheduler:notify(job)end local untilTime=scheduler.runtime.now()+math.max(0,seconds)repeat
scheduler.runtime.wait(math.min(0.1,math.max(0.001,untilTime-scheduler.runtime.now())))self:check()until scheduler.runtime.now()>=untilTime end function ctx:call(name,payload)self
:check()return scheduler.gateway:invoke(self,name,payload)end local active={job=job,ctx=ctx}self.active=active job.state,job.reason="running","Đang chạy"self:notify(job)active.
thread=self.runtime.defer(function()local success,outcome=pcall(job.definition.run,ctx)ctx.scope:close()if scheduler.active~=active or ctx.cancelled then return end scheduler.
active=nil if not success then job.enabled,job.state,job.reason=false,"error",tostring(outcome)elseif type(outcome)~="table"or not table.find({"waiting","completed"},outcome.state
)then job.enabled,job.state,job.reason=false,"error","Job không trả về trạng thái hợp lệ"else job.state,job.reason=outcome.state,outcome.reason or""if outcome.done then job.
enabled=false else if outcome.state=="waiting"then if outcome.progressed then job.waitSince=nil end job.waitSince=job.waitSince or scheduler.runtime.now()if scheduler.runtime.now(
)-job.waitSince>(job.definition.waitTimeout or 180)then job.enabled,job.state,job.reason=false,"error","Hết hạn chờ: "..job.reason end else job.waitSince=nil end scheduler.serial
+=1 job.sequence=scheduler.serial job.due=scheduler.runtime.now()+math.clamp(outcome.delay or 1,0.5,30)end end if not job.enabled and job.definition.stop then pcall(job.definition
.stop)end scheduler:notify(job)end)end function Scheduler:destroy()self:stopAll("Đã đóng menu")self.destroyed=true end return Scheduler end __modules["core/Scope"]=function()local
Scope={}Scope.__index=Scope function Scope.new()return setmetatable({closed=false,items={}},Scope)end function Scope:add(cleanup)assert(type(cleanup)=="function","cleanup must be a function"
)if self.closed then pcall(cleanup)else table.insert(self.items,cleanup)end return cleanup end function Scope:connect(signal,callback)local connection=signal:Connect(callback)self
:add(function()connection:Disconnect()end)return connection end function Scope:close()if self.closed then return end self.closed=true for i=#self.items,1,-1 do pcall(self.items[i]
)end table.clear(self.items)end return Scope end __modules["evidence/BloxProfile"]=function()local Profile={id="plock-source-323551c-observation-only",source="https://github.com/PlockScripts/BloxFruits/blob/323551c182c71cc4374ffac015ec150068552972/Utils/Module.luau"
,sourceCommit="323551c182c71cc4374ffac015ec150068552972",sourceLines={objects="21-45",places="234-239"},publisherLiveTested=false,places={[2753915549]=1,[85211729168715]=1,[
113741252407134]=1,[114279672983750]=1,[4442272183]=2,[79091703265657]=2,[7449423635]=3,[100117331123089]=3},}function Profile.roots(gameObject,player)local sea=Profile.places[
gameObject.PlaceId]assert(sea,"PlaceId không có trong nguồn đã đối chiếu; dùng chế độ đường dẫn tự chọn")local roots,warnings={},{}local function add(parent,path,name,depth,
textAllowed)local object,count=nil,0 if parent then for _,child in ipairs(parent:GetChildren())do if child.Name==name then object=child;count+=1 end end end if count>1 then table.
insert(warnings,"Bỏ qua root trùng tên: "..table.concat(path,"/"))return end if object then table.insert(roots,{object=object,path=path,depth=depth,textAllowed=textAllowed or
false})else table.insert(warnings,"Không thấy đường dẫn từ nguồn: "..table.concat(path,"/"))end end add(player,{"LocalPlayer","Data"},"Data",2)local replicated=gameObject:
GetService("ReplicatedStorage")add(replicated,{"ReplicatedStorage","Remotes"},"Remotes",1)local world=gameObject:GetService("Workspace")add(world,{"Workspace","Enemies"},"Enemies"
,2)local origin=world:FindFirstChild("_WorldOrigin")add(origin,{"Workspace","_WorldOrigin","Locations"},"Locations",1)return roots,warnings,{id=Profile.id,source=Profile.source,
sourceCommit=Profile.sourceCommit,seaFromPublicSource=sea,publisherLiveTested=false,actionReady=false}end return Profile end __modules["evidence/Recorder"]=function()local Profile
=__require("evidence/BloxProfile")local Recorder={}Recorder.__index=Recorder local function keyOf(path)local pieces={}for _,segment in ipairs(path)do table.insert(pieces,#segment
..":"..segment)end return table.concat(pieces,"/")end local function primitive(value:any):any local kind=type(value)if kind=="number"then return value==value and math.abs(value)<
math.huge and value or nil end if kind=="boolean"then return value end if kind=="string"then return string.sub(value,1,256)end return nil end function Recorder.new(gameObject,
player,now)return setmetatable({game=gameObject,player=player,now=now},Recorder)end function Recorder:resolve(path)assert(type(path)=="table"and#path>=1 and#path<=12,"Path cần 1–12 thành phần"
)for _,part in ipairs(path)do assert(type(part)=="string"and#part>0 and#part<=128,"Sai thành phần path")end local object if path[1]=="LocalPlayer"then object=self.player else
object=self.game:GetService(path[1])end for index=2,#path do local found for _,child in ipairs(object:GetChildren())do if child.Name==path[index]then assert(not found,"Path có tên trùng; không chọn một đối tượng tùy ý"
)found=child end end object=assert(found,"Không thấy path: "..table.concat(path,"/"))end return object end function Recorder:capture(ctx,options)options=options or{}local roots,
warnings,provenance local scope if options.path then roots={{object=self:resolve(options.path),path=options.path,depth=3,textAllowed=true}}warnings,provenance,scope={},{id="explicit-user-path"
,actionReady=false},keyOf(options.path)else roots,warnings,provenance=Profile.roots(self.game,self.player)scope=Profile.id end local frame={schema=1,environment={placeId=self.game
.PlaceId,placeVersion=self.game.PlaceVersion,universeId=self.game.GameId},capturedAt=self.now(),scope=scope,provenance=provenance,entries={},warnings=warnings,truncated=false,
ambiguous=false,nodes=0}local queue,head,maxNodes={},1,500 for _,root in ipairs(roots)do table.insert(queue,root)end while head<=#queue and frame.nodes<maxNodes do ctx:check()
local item=queue[head];head+=1 local object,path=item.object,item.path local row={path=table.clone(path),class=object.ClassName}local ok,reason=pcall(function()if object:IsA("ValueBase"
)then row.value=primitive(object.Value)if type(object.Value)=="string"and#object.Value>256 then row.valueTruncated=true end elseif object:IsA("Humanoid")then row.health,row.
maxHealth=primitive(object.Health),primitive(object.MaxHealth)elseif object:IsA("BasePart")then row.position={object.Position.X,object.Position.Y,object.Position.Z}elseif item.
textAllowed and(object:IsA("TextLabel")or object:IsA("TextButton"))then row.text=primitive(object.Text)row.visible=object.Visible row.textTruncated=#object.Text>256 elseif object:
IsA("GuiObject")then row.visible=object.Visible end end)if not ok then row.error=string.sub(tostring(reason),1,160)end frame.entries[keyOf(path)]=row frame.nodes+=1 if item.depth>
0 then local children=object:GetChildren()local names={}for _,child in ipairs(children)do names[child.Name]=(names[child.Name]or 0)+1 end table.sort(children,function(a,b)return a
.Name<b.Name end)local duplicates={}for _,child in ipairs(children)do if names[child.Name]>1 then frame.ambiguous=true if not duplicates[child.Name]then duplicates[child.Name]=
true table.insert(warnings,"Bỏ qua tên trùng: "..table.concat(path,"/").."/"..child.Name)end elseif#queue>=maxNodes then frame.truncated=true break else local childPath=table.
clone(path);table.insert(childPath,child.Name)table.insert(queue,{object=child,path=childPath,depth=item.depth-1,textAllowed=item.textAllowed})end end end if frame.nodes%40==0
then ctx:sleep(0.01,"Đang đọc snapshot: "..frame.nodes.." đối tượng")end end if head<=#queue then frame.truncated=true end ctx:check()assert(self.game.PlaceId==frame.environment.
placeId and self.game.PlaceVersion==frame.environment.placeVersion,"Môi trường đổi giữa lúc chụp; đã bỏ snapshot")frame.finishedAt=self.now()return frame end return Recorder end
__modules["evidence/Store"]=function()local Store={}Store.__index=Store local function copy(value:any,depth:number?):any depth=depth or 0 assert(depth<=16,"Observation quá sâu")if
type(value)~="table"then local kind=type(value)assert(kind=="string"or kind=="boolean"or kind=="number"or value==nil,"Observation chứa giá trị không tuần tự hóa được")if kind=="number"
then assert(value==value and math.abs(value)<math.huge,"Observation chứa số không hữu hạn")end return value end local result={}for key,child in pairs(value)do assert(type(key)=="string"
or type(key)=="number","Khóa observation không hợp lệ")result[key]=copy(child,depth+1)end return result end local function equal(a,b)if type(a)~=type(b)then return false end if
type(a)~="table"then return a==b end for key,value in pairs(a)do if not equal(value,b[key])then return false end end for key in pairs(b)do if a[key]==nil then return false end end
return true end function Store.new()return setmetatable({frames={},order={},serial=0},Store)end function Store:put(label,observation)assert(type(label)=="string"and#label>0 and#
label<=80,"Nhãn snapshot cần 1–80 ký tự")assert(type(observation)=="table"and observation.schema==1 and type(observation.environment)=="table"and type(observation.entries)=="table"
and type(observation.scope)=="string","Sai schema observation")local count=0 for key in pairs(observation.entries)do assert(type(key)=="string","Khóa entries phải là string")count
+=1 end assert(count<=2000,"Snapshot vượt 2000 entries")local cloned=copy(observation)if not self.frames[label]then table.insert(self.order,label)end self.serial+=1 cloned.
captureId=self.serial self.frames[label]=cloned while#self.order>6 do self.frames[table.remove(self.order,1)]=nil end return cloned.captureId end function Store:get(label)assert(
self.frames[label],"Chưa có snapshot: "..tostring(label))return copy(self.frames[label])end function Store:compare(beforeLabel,afterLabel)local before,after=self:get(beforeLabel),
self:get(afterLabel)for _,key in ipairs({"placeId","placeVersion","universeId"})do assert(before.environment[key]~=nil and before.environment[key]==after.environment[key],"Không so sánh khác môi trường: "
..key)end assert(before.scope==after.scope,"Hai snapshot không cùng phạm vi")local changes,keys={},{}for key in pairs(before.entries)do keys[key]=true end for key in pairs(after.
entries)do keys[key]=true end for key in pairs(keys)do local a,b=before.entries[key],after.entries[key]if not equal(a,b)then table.insert(changes,{key=key,kind=a==nil and"added"or(
b==nil and"removed"or"changed"),before=a,after=b})end end table.sort(changes,function(a,b)return a.key<b.key end)return{schema=1,beforeCapture=before.captureId,afterCapture=after.
captureId,changes=changes,environment=copy(before.environment),incomplete=before.truncated==true or after.truncated==true,ambiguous=before.ambiguous==true or after.ambiguous==true
,automationVerified=false,note="Chênh lệch quan sát không chứng minh nguyên nhân, schema remote hoặc hoàn thành nhiệm vụ."}end function Store:export()return{schema=1,labels=copy(
self.order),frames=copy(self.frames),automationVerified=false}end return Store end __modules["features/Common"]=function()local Common={}function Common.wait(reason,delay,
progressed)return{state="waiting",reason=reason,delay=delay or 3,progressed=progressed}end function Common.done(reason)return{state="completed",reason=reason,done=true}end
function Common.cycle(reason,delay)return{state="completed",reason=reason,delay=delay or 1}end function Common.snapshot(ctx)local state=ctx:call("player.snapshot",{})assert(type(
state)=="table"and table.find({1,2,3},state.sea),"snapshot thiếu Sea xác thực")assert(type(state.level)=="number"and state.level>=1 and state.level<math.huge,"snapshot thiếu level"
)assert(type(state.alive)=="boolean","snapshot thiếu alive")if ctx.memory.sea and ctx.memory.sea~=state.sea then local sent=ctx.memory.sent table.clear(ctx.memory)ctx.memory.sent=
sent ctx.memory.sea=state.sea return nil,"Sea thay đổi: đã bỏ mục tiêu cũ, sẽ đọc lại nhiệm vụ"end ctx.memory.sea=state.sea if not state.alive then return nil,"Chờ hồi sinh; không điều khiển nhân vật chết"
end return state end function Common.action(ctx,operation,payload)local response=ctx:call(operation,payload)assert(type(response)=="table"and response.accepted==true,type(response
)=="table"and response.reason or"Action không có xác nhận accepted")return response end function Common.once(ctx,key,operation,payload)ctx.memory.sent=ctx.memory.sent or{}if ctx.
memory.sent[key]then return false end local count=0 for _ in pairs(ctx.memory.sent)do count+=1 end assert(count<256,"Quá nhiều action chưa dọn; dừng để kiểm tra tiến độ")ctx.
memory.sent[key]=true Common.action(ctx,operation,payload)return true end function Common.selected(app,key,catalogName)local id=app.config:get(key)if id==""then return false,"Chưa chọn mục tiêu; catalog xác thực có thể đang thiếu"
end for _,item in ipairs(app.adapter.catalog[catalogName]or{})do if item.id==id then return true end end return false,"Mục tiêu không nằm trong catalog xác thực: "..id end
function Common.validRevision(value)return(type(value)=="string"and#value>0 and#value<=128)or(type(value)=="number"and value==value and math.abs(value)<math.huge)end function
Common.confirmStage(ctx,op,payload,before)local after=ctx:call(op,payload)assert(type(after)=="table","Dữ liệu trạng thái không hợp lệ")assert(Common.validRevision(before.revision
)and Common.validRevision(after.revision),"Thiếu/sai revision; không thể xác nhận tiến độ")if after.revision==before.revision then return false,after end return true,after end
return Common end __modules["features/Expeditions"]=function()local Common=__require("features/Common")local Combat=__require("combat/Combat")local Expeditions={}function
Expeditions.definition(app,kind)local prefix=kind=="raid"and"raid"or"event"return{requires={"player.snapshot",prefix..".inspect"},available=function()return Common.selected(app,
kind..".target",kind)end,run=function(ctx)local player,reason=Common.snapshot(ctx)if not player then return Common.wait(reason)end local payload={id=app.config:get(kind..".target"
),sea=player.sea}local status=ctx:call(prefix..".inspect",payload)ctx:status(kind=="raid"and"Raid"or"Sea Event",payload.id,tostring(status.progress or""),status.reason)if status.
eligible~=true then return Common.wait(status.reason or"Chưa đủ điều kiện/vật phẩm",8)end if status.localWork==true then assert(status.automatic==true,"Thiếu quyền tự động cho bước cục bộ"
)if status.targetId then local ready,missing=app.adapter:check(Combat.requires)if not ready then return Common.wait(missing)end ctx.memory.sessionGuard={kind=prefix,id=payload.id}
return app.combat:engage(ctx,status.targetId)elseif status.position then local ok,why,progressed=app.movement:go(ctx,status.position,8)return Common.wait(ok and"Đã tới đảo; sẽ đọc lại timer và NPC"
or why,2,progressed==true)end return Common.wait(status.reason or"Chờ dữ liệu phiên thay đổi",3)end if status.completed==true then if kind=="raid"and app.config:get("raid.awaken")
then local ok,missing=app.adapter:check({"raid.awakening","raid.awaken"})if not ok then return Common.wait(missing)end local awakening=ctx:call("raid.awakening",payload)if
awakening.completed==true then return Common.done("Awakening được xác nhận")end if awakening.eligible~=true then return Common.wait(awakening.reason or"Chưa đủ điều kiện awakening"
)end assert(app.adapter.methods["raid.awaken"].mode=="spend","Awakening phải qua budget")assert(Common.validRevision(awakening.revision),"Thiếu revision awakening")Common.once(ctx
,"awaken:"..payload.id..":"..tostring(awakening.revision),"raid.awaken",{id=payload.id,revision=awakening.revision})local after=ctx:call("raid.awakening",payload)if after.
completed==true then return Common.done("Đã xác nhận awakening")end return Common.wait("Chờ xác nhận awakening; không gửi lại yêu cầu",3)end return Common.done("Đã đọc xác nhận hoàn thành "
..payload.id)end if status.manual==true then return Common.wait("Cần tham gia: "..tostring(status.instructions or status.reason),8)end if status.automatic~=true then return Common
.wait("Bước chưa có logic tự động xác thực",8)end assert(Common.validRevision(status.revision)and type(status.stepId)=="string","Thiếu step/revision")local operation=status.spends
==true and prefix..".purchase"or prefix..".step"local supported,missing=app.adapter:check({operation})if not supported then return Common.wait(missing)end if status.spends==true
then assert(app.adapter.methods[operation].mode=="spend","Purchase phải qua budget")end Common.once(ctx,prefix..":"..payload.id..":"..tostring(status.revision),operation,{id=
payload.id,step=status.stepId,revision=status.revision})local changed=Common.confirmStage(ctx,prefix..".inspect",payload,status)if changed then ctx.memory.sent=nil end return
Common.wait(changed and"Đã xác nhận bước mới; tiếp tục"or"Đợi tiến độ; không gửi trùng lệnh",2,changed)end}end return Expeditions end __modules["features/Farm"]=function()local
Common=__require("features/Common")local QuestSelector=__require("quests/QuestSelector")local Combat=__require("combat/Combat")local SeaUnlock=__require("features/SeaUnlock")local
InitialQuest=__require("features/InitialQuest")local Farm={}local function approach(app,ctx,id)if not app.adapter.methods["quest.approach"]then return true end local result=ctx:
call("quest.approach",{id=id})return result.inRange==true,result.reason or"Đang đi tới NPC nhiệm vụ",result.progressed==true end local function forget(ctx,key)if key and ctx.
memory.sent then ctx.memory.sent[key]=nil if next(ctx.memory.sent)==nil then ctx.memory.sent=nil end end end local function findQuest(catalog,id,sea)for _,quest in ipairs(catalog
or{})do if quest.id==id and quest.sea==sea then return quest end end return nil end local function inspect(ctx,id)local status=ctx:call("quest.inspect",{id=id})assert(type(status)
=="table"and type(status.eligible)=="boolean"and type(status.active)=="boolean","quest.inspect thiếu eligible/active")if status.questId~=nil then assert(status.questId==id,"Reader trả trạng thái của quest khác"
)end return status end local function conflict(status,id)if status.activeQuestId and status.activeQuestId~=id then return"Đang có quest khác: "..tostring(status.activeQuestId).."; không tự bỏ hoặc ghi đè nhiệm vụ"
end return nil end function Farm.definition(app)local requirements={"player.snapshot","quest.inspect","quest.accept","target.select"}for _,name in ipairs(Combat.requires)do table.
insert(requirements,name)end return{requires=requirements,stop=function()app.scheduler.jobs.farm.memory.initialRequested=nil if app.live and app.live.releaseQuestObserver then app
.live:releaseQuestObserver()end end,available=function()if#(app.adapter.catalog.quests or{})==0 and not(app.live and app.live.definition)then return false,"Thiếu catalog quest theo level và Sea 1/2/3"
end if app.config:get("combat.skills")then return app.adapter:check({"combat.skills","combat.cast"})end return true end,run=function(ctx)local state,reason=Common.snapshot(ctx)if
not state then return Common.wait(reason)end local selectedSea=app.config:get("farm.sea")if selectedSea~="Auto"and tonumber(selectedSea)~=state.sea then return Common.wait("Đang ở Sea "
..state.sea.."; hãy dùng Travel để chuyển Sea trước")end local unlockDue=app.config:get("farm.unlockSeas")and((state.sea==1 and state.level>=700)or(state.sea==2 and state.level>=
1500))if unlockDue and ctx.memory.unlockChain and not ctx.memory.farmQuest and not ctx.memory.farmNext then return SeaUnlock.run(app,ctx,state)end if#(app.adapter.catalog.quests
or{})==0 and app.live and app.live.definition then ctx:status("Kết nối Auto Farm","Đọc dữ liệu nhiệm vụ","","Chờ game tải, có giới hạn thời gian")app.live:connect(ctx)end local
catalog=app.adapter.catalog.quests local initial=InitialQuest.run(app,ctx,state)if initial then return initial end if ctx.memory.farmNext then local pending=ctx.memory.farmNext
local nextStatus=inspect(ctx,pending)ctx:status("Đợi nhiệm vụ kế tiếp",pending,"","Đối chiếu lệnh đã gửi, không gửi lại")if nextStatus.active==true and nextStatus.completed~=true
and not conflict(nextStatus,pending)then forget(ctx,ctx.memory.farmNextKey)ctx.memory.farmQuest,ctx.memory.farmNext,ctx.memory.farmNextKey=pending,nil,nil return Common.cycle("Đã đọc xác nhận nhiệm vụ kế tiếp"
,1)end return Common.wait("Chờ xác nhận nhiệm vụ mới; không gửi trùng lệnh nhận",3)end local quest,current if not ctx.memory.farmQuest and app.adapter.methods["quest.active"]then
current=ctx:call("quest.active",{})end if unlockDue and not ctx.memory.farmQuest then if not current or not current.visible or(state.sea==2 and not current.id)then ctx.memory.
unlockChain=true return SeaUnlock.run(app,ctx,state)end end if ctx.memory.farmQuest then quest=findQuest(catalog,ctx.memory.farmQuest,state.sea)assert(quest,"Quest đang xử lý đã mất khỏi catalog; không tự đổi nhiệm vụ"
)else if current then if current.visible and not current.id then return Common.wait(current.reason or"Chưa nhận diện được nhiệm vụ đang có",5)end if current.id then quest=
findQuest(catalog,current.id,state.sea)end end quest=quest or QuestSelector.choose(catalog,state.sea,state.level,state.position)end if not quest and app.live and app.live.
definition then local attempts=ctx.memory.catalogAttempts or 0 assert(attempts<3,"Đã làm mới 3 lần nhưng chưa có quest đúng LV "..state.level.." / Sea "..state.sea.."; cần dữ liệu NPC/quest của phiên này. Không đoán vị trí."
)ctx.memory.catalogAttempts=attempts+1 ctx:status("Đọc lại quest theo cấp","LV "..state.level,tostring(attempts+1).."/3","Catalog có thể chưa tải NPC khởi đầu")app.live:connect(
ctx)catalog=app.adapter.catalog.quests quest=QuestSelector.choose(catalog,state.sea,state.level,state.position)end if not quest then return Common.wait("Chưa có quest xác thực cho cấp "
..state.level.." / Sea "..state.sea,10)end ctx.memory.catalogAttempts=nil local status=inspect(ctx,quest.id)ctx:status("Nhiệm vụ",quest.label or quest.id,tostring(status.progress
or"?").."/"..tostring(status.total or"?"))local mismatch=conflict(status,quest.id)if mismatch then return Common.wait(mismatch,5)end if status.eligible~=true then return Common.
wait(status.reason or"Chưa đủ điều kiện nhận quest")end ctx.memory.farmQuest=quest.id if status.completed==true then if status.claimRequired==true and status.rewardClaimed~=true
then local ready,missing=app.adapter:check({"quest.claim"})if not ready then return Common.wait(missing)end Common.once(ctx,"claim:"..quest.id,"quest.claim",{id=quest.id})status=
inspect(ctx,quest.id)if status.rewardClaimed~=true then return Common.wait("Đã yêu cầu nhận thưởng; chưa đọc được xác nhận")end elseif status.rewardClaimed~=true then return
Common.wait("Chờ xác nhận thưởng/hoàn thành từ game")end forget(ctx,"accept:"..quest.id)forget(ctx,"claim:"..quest.id)if unlockDue then if status.active then return Common.wait("Đã đối chiếu thưởng; chờ quest đóng trước khi mở Sea"
,2)end ctx.memory.farmQuest,ctx.memory.unlockChain=nil,true return SeaUnlock.run(app,ctx,state)end assert(Common.validRevision(status.revision),"Cần revision/instance quest để nhận vòng tiếp theo an toàn"
)local nextQuest=QuestSelector.choose(catalog,state.sea,state.level,state.position)if not nextQuest then return Common.wait("Đã xác nhận thưởng; chưa có quest tiếp theo đúng level"
,10)end if nextQuest.id~=quest.id then local nextStatus=inspect(ctx,nextQuest.id)local nextConflict=conflict(nextStatus,nextQuest.id)if nextConflict and nextStatus.activeQuestId~=
quest.id then return Common.wait(nextConflict)end if not nextStatus.eligible then return Common.wait(nextStatus.reason or"Quest kế tiếp chưa đủ điều kiện")end end local ready,why,
progressed=approach(app,ctx,nextQuest.id)if not ready then return Common.wait(why,1,progressed)end ctx.memory.farmNext=nextQuest.id ctx.memory.farmNextKey="nextQuest:"..quest.id..":"
..tostring(status.revision)..":"..nextQuest.id Common.once(ctx,ctx.memory.farmNextKey,"quest.accept",{id=nextQuest.id})local nextStatus=inspect(ctx,nextQuest.id)if nextStatus.
active~=true or nextStatus.completed==true or conflict(nextStatus,nextQuest.id)then return Common.wait("Chờ xác nhận nhiệm vụ mới; không gửi trùng lệnh nhận",3)end ctx.memory.
farmQuest=nextQuest.id forget(ctx,ctx.memory.farmNextKey)ctx.memory.farmNext=nil ctx.memory.farmNextKey=nil return Common.cycle("Thưởng và nhiệm vụ tiếp theo đã được xác nhận",2)
end if status.active~=true then local ready,why,progressed=approach(app,ctx,quest.id)if not ready then return Common.wait(why,1,progressed)end Common.once(ctx,"accept:"..quest.id,"quest.accept"
,{id=quest.id})status=inspect(ctx,quest.id)if status.active~=true or conflict(status,quest.id)then return Common.wait("Chưa xác nhận đã nhận đúng nhiệm vụ",3)end end forget(ctx,"accept:"
..quest.id)local target=ctx:call("target.select",{kind="quest",id=quest.id})if not target.id then if app.adapter.methods["target.search"]then local search=ctx:call("target.search"
,{kind="quest",id=quest.id})return Common.wait(search.reason or"Đang tìm mục tiêu nhiệm vụ",2,search.progressed==true)end return Common.wait(target.reason or"Chờ mục tiêu nhiệm vụ xuất hiện"
,4)end return app.combat:engage(ctx,target.id)end}end return Farm end __modules["features/Fruit"]=function()local Common=__require("features/Common")local Fruit={}function Fruit.
definition(app)return{requires={"player.snapshot","fruit.scan"},available=function()local needed={}if app.config:get("fruit.pickup")then table.insert(needed,"fruit.pickup");table.
insert(needed,"fruit.inspect")end if app.config:get("fruit.store")then table.insert(needed,"fruit.store");table.insert(needed,"fruit.inspect")end return app.adapter:check(needed)
end,run=function(ctx)local state,reason=Common.snapshot(ctx)if not state then return Common.wait(reason)end local fruits=ctx:call("fruit.scan",{})assert(type(fruits)=="table","fruit.scan phải trả danh sách"
)local seen=ctx.memory.seen or{}ctx.memory.seen=seen local current={}for _,fruit in ipairs(fruits)do assert(type(fruit.id)=="string","Fruit phải có id ổn định trong lần spawn")
current[fruit.id]=true if not seen[fruit.id]then seen[fruit.id]=true app.notify("Phát hiện fruit: "..tostring(fruit.label or fruit.id))end ctx:status("Fruit",fruit.label or fruit.
id,tostring(#fruits).." phát hiện")if app.config:get("fruit.pickup")and fruit.canPickup==true then if app.adapter.methods["fruit.approach"]then local approach=ctx:call("fruit.approach"
,{id=fruit.id})if not approach.inRange then return Common.wait(approach.reason or"Đang tới fruit",2,approach.progressed==true)end end local status=ctx:call("fruit.inspect",{id=
fruit.id})if status.owned~=true then Common.once(ctx,"pick:"..fruit.id,"fruit.pickup",{id=fruit.id})end end if app.config:get("fruit.store")then local status=ctx:call("fruit.inspect"
,{id=fruit.id})if status.owned==true and status.stored~=true and status.canStore==true then Common.once(ctx,"store:"..fruit.id,"fruit.store",{id=fruit.id})local after=ctx:call("fruit.inspect"
,{id=fruit.id})if after.stored==true then app.notify("Đã xác nhận cất fruit: "..tostring(fruit.label or fruit.id))end end end end for id in pairs(seen)do if not current[id]then
seen[id]=nil if ctx.memory.sent then ctx.memory.sent["pick:"..id]=nil ctx.memory.sent["store:"..id]=nil end end end return Common.cycle("Đã quét: "..#fruits.." fruit; nhặt/cất chỉ khi đủ điều kiện"
,8)end}end return Fruit end __modules["features/Hunts"]=function()local Common=__require("features/Common")local Combat=__require("combat/Combat")local Hunts={}function Hunts.
definition(app,kind)local requires={"player.snapshot","target.select","hunt.inspect"}for _,operation in ipairs(Combat.requires)do table.insert(requires,operation)end return{
requires=requires,stop=function()if kind=="boss"and app.live and app.live.releaseQuestObserver then app.live:releaseQuestObserver()end if kind=="materials"and app.scheduler and
app.scheduler.jobs.materials then app.scheduler.jobs.materials.memory.materialProgress=nil end end,available=function()if kind~="combat"then local ok,reason=Common.selected(app,
kind..".target",kind)if not ok then return false,reason end end if app.config:get("combat.skills")then return app.adapter:check({"combat.skills","combat.cast"})end return true end
,run=function(ctx)local state,reason=Common.snapshot(ctx)if not state then return Common.wait(reason)end local id=kind=="combat"and app.config:get("combat.mastery")or app.config:
get(kind..".target")local payload={kind=kind,id=id,sea=state.sea}local hunt=ctx:call("hunt.inspect",payload)if hunt.eligible~=true then return Common.wait(hunt.reason or"Thiếu điều kiện/vật phẩm"
)end local questKey="huntQuest:"..id if hunt.questRequired==true and hunt.questActive~=true then local supported,missing=app.adapter:check({"hunt.acceptQuest"})if not supported
then return Common.wait(missing)end if hunt.questId and app.adapter.methods["quest.approach"]then local approach=ctx:call("quest.approach",{id=hunt.questId})if not approach.
inRange then return Common.wait(approach.reason or"Đang tới NPC nhận quest boss",1,approach.progressed==true)end end Common.once(ctx,questKey,"hunt.acceptQuest",payload)local
verified=ctx:call("hunt.inspect",payload)if verified.questActive~=true then return Common.wait("Chưa xác nhận quest của mục tiêu")end hunt=verified end if hunt.questRequired==true
and hunt.questActive==true and ctx.memory.sent then ctx.memory.sent[questKey]=nil end if kind=="materials"then assert(type(hunt.count)=="number"and hunt.count>=0 and hunt.count<
math.huge and hunt.count%1==0,"Không có số nguyên liệu hợp lệ từ inventory")local desired=app.config:get("materials.count")ctx:status("Thu thập",id,hunt.count.."/"..desired)if
hunt.count>=desired then return Common.done("Inventory đã đủ "..desired.." "..id)end local now=app.runtime.now()local progress=ctx.memory.materialProgress if not progress or
progress.id~=id then progress={id=id,count=hunt.count,since=now}ctx.memory.materialProgress=progress elseif hunt.count>progress.count then progress.since=now end progress.count=
hunt.count assert(now-progress.since<app.config:get("materials.noDropTimeout"),"Đã dừng: inventory không tăng trong "..app.config:get("materials.noDropTimeout").." giây. Kiểm tra nguồn NPC, giới hạn inventory hoặc tăng thời gian chờ."
)else ctx:status(kind=="boss"and"Theo dõi boss"or"Luyện mastery",id,tostring(hunt.progress or""))end local target=ctx:call("target.select",payload)if not target.id then if kind~="combat"
and app.adapter.methods["target.search"]then local search=ctx:call("target.search",payload)return Common.wait(search.reason or"Đang tìm spawn",3,search.progressed==true)end return
Common.wait(target.reason or"Chờ mục tiêu xuất hiện",5)end return app.combat:engage(ctx,target.id)end}end return Hunts end __modules["features/InitialQuest"]=function()local
Common=__require("features/Common")local LevelFarm=__require("features/LevelFarm")local QuestSelector=__require("quests/QuestSelector")local InitialQuest={}function InitialQuest.
start(app)local ok,reason=app.adapter:check({"quest.bootstrap","quest.active","quest.approach"})if not ok then return false,reason end ok,reason=LevelFarm.start(app)if ok then app
.scheduler.jobs.farm.memory.initialRequested=true end return ok,ok and"Đến NPC nhận quest đầu tiên; chỉ Farm sau khi đọc được xác nhận"or reason end function InitialQuest.run(app,
ctx,state)if not ctx.memory.initialRequested then return nil end assert(app.live and app.live.definition,"Thiếu kết nối nhận quest đầu tiên")local current=ctx:call("quest.active",{
})local receipt=app.live.initialQuest if receipt then assert(receipt.sea==state.sea,"Sea đã thay đổi; yêu cầu quest cũ chưa đối soát")if not current.unknown and current.id==
receipt.id then receipt.confirmed=true ctx.memory.initialRequested=nil return Common.cycle("Đã đọc đúng quest trong GUI; tiếp tục Auto Farm",0.5)end ctx:status("Xác minh quest đầu tiên"
,receipt.id,"Đã gửi 1/1",current.reason)assert(not receipt.confirmed,"Yêu cầu đầu tiên đã dùng trong phiên này; không gửi lại khi GUI mất")assert(app.runtime.now()-receipt.at<20,"Đã gửi nhận quest một lần nhưng sau 20 giây chưa đọc được xác nhận. Chưa đánh/chưa báo thành công. Bấm Kiểm tra khung nhiệm vụ; không chạy lại loader để thử gửi liên tục."
)return Common.wait(current.reason or"Chờ game hiển thị đúng nhiệm vụ đã yêu cầu; không gửi lại",1)end if not current.unknown then ctx.memory.initialRequested=nil return nil end
if current.code~="missing-frame"then return Common.wait(current.reason,2)end local quest=QuestSelector.choose(app.adapter.catalog.quests,state.sea,state.level,state.position)if
not quest then return Common.wait("Chưa có quest/NPC phù hợp cấp hiện tại; làm mới dữ liệu game",5)end ctx:status("Nhận quest đầu tiên",quest.label or quest.id,"Chưa gửi","Đến NPC từ catalog của phiên game"
)local approach=ctx:call("quest.approach",{id=quest.id})if not approach.inRange then return Common.wait(approach.reason or"Đang tới NPC",1,approach.progressed)end local response=
ctx:call("quest.bootstrap",{id=quest.id})return Common.wait(response.reason or"Chờ đọc xác nhận quest",1)end return InitialQuest end __modules["features/LevelFarm"]=function()
local LevelFarm={}function LevelFarm.start(app,jobId)jobId=jobId or"farm"assert(jobId=="farm"or jobId=="seaUnlock","Sai tác vụ khởi động nhanh")local function fail(reason)local
job=app.scheduler.jobs[jobId]if job and not job.enabled then job.state,job.reason="waiting",reason app.scheduler:notify(job)end return false,reason end if not app.live or not app.
live.definition then return fail("Không có adapter Blox Fruits cho phiên này")end if app.gateway.uncertain then return fail("Lệnh trước chưa rõ kết quả; kiểm tra quest/inventory trước khi chạy tiếp"
)end local state=app.live.world:snapshot()if type(state.level)~="number"or state.level<1 then return fail("Chưa đọc được cấp hiện tại; chờ game tải nhân vật")end local tools,
chosen=app.live.world:tools(),nil for _,category in ipairs({"Melee","Sword"})do for _,tool in ipairs(tools)do if tool.ToolTip==category and tool.Enabled then chosen=tool;break end
end if chosen then break end end if not chosen then for _,category in ipairs({"Melee","Sword"})do for _,tool in ipairs(tools)do if tool.ToolTip==category then chosen=tool;break
end end if chosen then break end end end if not chosen then return fail("Chưa thấy Tool Melee/Sword trong Backpack hoặc Character; chờ Combat tải hoặc trang bị vũ khí trước")end
app.scheduler:stopAll("Chuyển sang Auto Farm LV")for key,value in pairs({["farm.sea"]="Auto",["combat.weapon"]=chosen.Name,["travel.mode"]="Tween",["combat.input"]="Auto",["combat.skills"
]=false,["combat.trainMastery"]=false})do assert(app:setConfig(key,value))end local ok,reason=app.scheduler:enable(jobId)if not ok then return false,reason end if app.ui then app.
ui:setHidden(true)end return true,(jobId=="farm"and"Auto Farm LV "or"Chuỗi mở Sea • LV ")..state.level.." • "..chosen.Name.." • Tween"end return LevelFarm end __modules["features/Race"
]=function()local Common=__require("features/Common")local Race={}function Race.definition(app)return{requires={"player.snapshot","race.inspect"},waitTimeout=300,run=function(ctx)
local state,reason=Common.snapshot(ctx)if not state then return Common.wait(reason)end assert(type(state.race)=="string"and#state.race>0,"Chưa xác định được race")local version=
tonumber(string.sub(app.config:get("race.version"),2))local payload={race=state.race,version=version}local status=ctx:call("race.inspect",payload)assert(type(status)=="table","race.inspect không trả trạng thái hợp lệ"
)if status.race~=nil and status.race~=state.race then return Common.wait("Race đã đổi trong khi đọc; kiểm tra lại trước khi tiếp tục",3)end assert(status.currentVersion==nil or(
type(status.currentVersion)=="number"and status.currentVersion%1==0 and status.currentVersion>=1 and status.currentVersion<=4),"Phiên bản race không hợp lệ")if type(status.
currentVersion)=="number"and status.currentVersion>=version then return Common.done("Đã đọc xác nhận "..state.race.." V"..status.currentVersion)end if status.version~=nil then
assert(status.version==version,"Reader trả phiên bản race khác")end ctx:status("Race V"..version,state.race.." • "..tostring(status.stepLabel or"Kiểm tra điều kiện"),tostring(
status.progress or""))if status.eligible~=true then return Common.wait(status.reason or"Chưa đủ điều kiện race",10)end assert(type(status.stepId)=="string"and#status.stepId>0 and
Common.validRevision(status.revision),"Thiếu step/revision của nhiệm vụ race")if status.manual==true or status.requiresOtherPlayers==true then return Common.wait("Cần người dùng tham gia: "
..tostring(status.instructions or status.reason or status.stepLabel),10)end if status.automatic~=true then return Common.wait("Bước chưa được xác nhận có thể tự động: "..status.
stepId,10)end local method=status.spends==true and"race.purchase"or"race.step"local ok,missing=app.adapter:check({method})if not ok then return Common.wait(missing)end if status.
spends==true then assert(app.adapter.methods[method].mode=="spend","race.purchase phải đi qua budget")end Common.once(ctx,"race:"..state.race..":"..version..":"..status.stepId..":"
..tostring(status.revision),method,{race=state.race,version=version,step=status.stepId,revision=status.revision})local changed,after=Common.confirmStage(ctx,"race.inspect",payload
,status)if not changed then return Common.wait("Bước đã gửi; chưa thấy tiến độ race thay đổi",5)end ctx.memory.sent=nil return Common.cycle("Tiến độ race đã thay đổi: "..tostring(
after.stepLabel or after.stepId),2)end}end return Race end __modules["features/SeaUnlock"]=function()local Common=__require("features/Common")local Combat=__require("combat/Combat"
)local Unlock={}local function pendingReason(step)if step=="detective"then return"Đã gửi yêu cầu Key; chưa thấy Key hoặc đã mất sau hồi sinh. Kiểm tra/gặp Detective thủ công; script không tự gửi lại."
elseif step=="begin"then return"Đã gửi Begin; chờ rip_indra tải lại hoặc ZQuest đổi. Nếu thử thách đã kết thúc mà chưa qua bước, gặp King Red Head thủ công; không tự gửi lại."
elseif step=="bartilo"then return"Đã gửi quest Bartilo; chờ UI/tiến độ server. Nếu bạn đã bỏ quest, nhận lại thủ công ở Bartilo; không tự gửi trùng."elseif step=="travel2"or step
=="travel3"then return"Đã gửi chuyển Sea; chờ teleport thực. Sau teleport hãy chạy lại loader; chưa báo tới đích."end return"Đã gửi "..step.."; chờ tiến độ server thay đổi, không gửi lại."
end function Unlock.run(app,ctx,player)local ready,reason=app.adapter:check({"seaUnlock.inspect","seaUnlock.action"})if not ready then return Common.wait(reason)end local state=
ctx:call("seaUnlock.inspect",{})ctx:status("Mở Sea "..math.min(player.sea+1,3),state.label or state.step or"Đọc tiến độ",state.progress or"",state.reason)if state.completed and
player.sea==3 then return Common.done("Đã đọc nhân vật ở Sea 3")end if not state.eligible then return Common.wait(state.reason or"Chưa đủ điều kiện",5)end if state.manual then
return Common.wait(state.reason or"Cần thực hiện thủ công bước này",8)end local pending=ctx.memory.unlockPending if pending and pending.step~=state.step then ctx.memory.
unlockPending=nil pending=nil end local key=state.action and("unlock:"..player.sea..":"..state.step)or nil if not pending and key and ctx.memory.sent and ctx.memory.sent[key]then
pending={key=key,step=state.step}ctx.memory.unlockPending=pending end if pending then return Common.wait(pendingReason(pending.step),3)end if state.targetId then local combatReady
,missing=app.adapter:check(Combat.requires)if not combatReady then return Common.wait(missing)end return app.combat:engage(ctx,state.targetId)end if state.equip then local
equipped,why=app.combat:equip(state.equip)if not equipped then return Common.wait(why)end end if state.position then local reached,why,progressed=app.movement:go(ctx,state.
position,8)if not reached then return Common.wait(why or"Đang tới vị trí nhiệm vụ mở Sea",1,progressed==true)end end if state.action then ctx.memory.unlockPending={key=key,step=
state.step}Common.once(ctx,key,"seaUnlock.action",{action=state.action})return Common.wait("Đã gửi "..state.step.."; đọc lại tiến độ server",2,true)end return Common.wait(state.
reason or"Chờ trạng thái nhiệm vụ đổi",3)end function Unlock.definition(app)return{requires={"player.snapshot","seaUnlock.inspect","seaUnlock.action"},waitTimeout=300,stop=
function()if app.live and app.live.releaseQuestObserver then app.live:releaseQuestObserver()end end,run=function(ctx)local state,reason=Common.snapshot(ctx)if not state then
return Common.wait(reason)end return Unlock.run(app,ctx,state)end}end return Unlock end __modules["features/Stats"]=function()local Common=__require("features/Common")local Stats={
}Stats.keys={"melee","defense","sword","gun","fruit"}function Stats.allocate(points,weights,room)assert(type(points)=="number"and points>=0 and points%1==0 and points<math.huge,"Invalid point count"
)local result,left={},points for _,key in ipairs(Stats.keys)do local weight,capacity=weights[key],room[key]assert(type(weight)=="number"and weight>=0 and weight<math.huge,"Invalid weight"
)assert(type(capacity)=="number"and capacity>=0 and capacity%1==0 and capacity<math.huge,"Invalid headroom")result[key]=0 end while left>0 do local sum=0 for _,key in ipairs(Stats
.keys)do if result[key]<room[key]then sum+=weights[key]end end if sum<=0 then break end local remainder,allocated,batch={},0,left for index,key in ipairs(Stats.keys)do if weights[
key]>0 and result[key]<room[key]then local share=batch*weights[key]/sum local count=math.min(math.floor(share),room[key]-result[key])result[key]+=count allocated+=count table.
insert(remainder,{key=key,value=share-math.floor(share),index=index})end end left-=allocated table.sort(remainder,function(a,b)if a.value==b.value then return a.index<b.index end
return a.value>b.value end)for _,item in ipairs(remainder)do if left<=0 then break end if result[item.key]<room[item.key]then result[item.key]+=1;left-=1 end end if allocated==0
and#remainder==0 then break end end return result end function Stats.definition(app)return{requires={"stats.inspect","stats.allocate"},run=function(ctx)assert(app.adapter.methods["stats.allocate"
].mode=="spend","Stats phải qua cổng budget Points")local status=ctx:call("stats.inspect",{})assert(type(status.points)=="number"and type(status.room)=="table"and type(status.
values)=="table","Thiếu dữ liệu stats")ctx:status("Stats","Phân bổ điểm",tostring(status.points).." điểm chưa dùng")if ctx.memory.pending then local pending=ctx.memory.pending
local verified=true for key,count in pairs(pending.allocation)do if type(status.values[key])~="number"or status.values[key]<pending.values[key]+count then verified=false end end
if not verified then return Common.wait("Chờ xác nhận từng stat; không gửi lại lệnh",3)end ctx.memory.pending=nil return Common.cycle("Đã xác nhận phân bổ từ giá trị stat thực",2)
end if status.points<=0 then return Common.wait("Chờ có điểm mới",10)end local weights={}for _,key in ipairs(Stats.keys)do weights[key]=app.config:get("stats."..key)end local
allocation=Stats.allocate(math.min(status.points,app.config:get("stats.batch")),weights,status.room)local total=0 for _,count in pairs(allocation)do total+=count end if total==0
then return Common.wait("Tỷ lệ đều bằng 0 hoặc các chỉ số đã đạt giới hạn",10)end ctx.memory.pending={allocation=allocation,values=table.clone(status.values)}Common.action(ctx,"stats.allocate"
,{allocation=allocation,points=total,revision=status.revision})return Common.wait("Đã gửi phân bổ; chờ đọc xác nhận",2)end}end return Stats end __modules["features/Travel"]=
function()local Common=__require("features/Common")local Travel={}function Travel.definition(app)return{requires={"player.snapshot","travel.inspect","travel.arrived"},available=
function()return Common.selected(app,"travel.target","travel")end,run=function(ctx)local player,reason=Common.snapshot(ctx)if not player then return Common.wait(reason)end local
payload={id=app.config:get("travel.target"),sea=player.sea}local route=ctx:call("travel.inspect",payload)ctx:status("Di chuyển",payload.id,"",route.reason)if route.eligible~=true
then return Common.wait(route.reason or"Chưa đủ điều kiện di chuyển")end local arrived=ctx:call("travel.arrived",payload)if arrived.arrived==true then return Common.done("Đã xác nhận đến "
..payload.id)end if route.mode=="walk"then local ok,message,progressed=app.movement:go(ctx,route.position,app.config:get("travel.timeout"))if not ok then return Common.wait(
message,3,progressed==true)end elseif route.mode=="transition"then local ok,missing=app.adapter:check({"travel.transition"})if not ok then return Common.wait(missing)end Common.
once(ctx,"transition:"..payload.id,"travel.transition",payload)return Common.wait("Đã yêu cầu chuyển khu vực; kiểm tra lại khi tới nơi. Không tự inject lại.",10)else return Common
.wait("Route cần phương thức di chuyển chưa được triển khai: "..tostring(route.mode),10)end local after=ctx:call("travel.arrived",payload)if after.arrived==true then return Common
.done("Đã đọc xác nhận đến nơi")end return Common.wait("Đã đi hết route nhưng chưa xác nhận tới địa điểm",3)end}end return Travel end __modules["game/BloxAdapter"]=function()local
Profile=__require("evidence/BloxProfile")local World=__require("game/ObservedWorld")local Catalog=__require("game/QuestCatalog")local QuestActions=__require("game/QuestActions")
local CombatActions=__require("game/CombatActions")local InventoryActions=__require("game/InventoryActions")local HuntActions=__require("game/HuntActions")local MaterialCatalog=
__require("game/MaterialCatalog")local SessionActions=__require("game/SessionActions")local SeaUnlockActions=__require("game/SeaUnlockActions")local Bridge={}Bridge.__index=Bridge
Bridge.evidence="Source-backed beta; live schema guards, not live-tested. Protocol: Defy-cloud gist 600fee735daf528c43c7e55f937be4838c0a9614; paths: Plock 323551c182c71cc4374ffac015ec150068552972"
local allowed={StartQuest=true,AddPoint=true,getInventory=true,StoreFruit=true,TravelMain=true,TravelDressrosa=true,TravelZou=true,Wenlocktoad=true,Alchemist=true,
DressrosaQuestProgress=true,BartiloQuestProgress=true,GetUnlockables=true,ZQuestProgress=true}local travelCommands={TravelMain=1,TravelDressrosa=2,TravelZou=3}local moduleRequire=
require function Bridge:add(name,mode,run,interval,timeout,quote)local localControl={["quest.approach"]=true,["target.search"]=true,["combat.approach"]=true,["combat.attack"]=true
,["fruit.approach"]=true}self.definition.methods[name]={mode=mode,evidence=Bridge.evidence,run=run,interval=interval or 1,timeout=timeout or 8,quote=quote,localControl=
localControl[name]==true}end function Bridge:invoke(ctx,command,...)assert(allowed[command],"Lệnh không có trong danh sách đã đối chiếu")local waitTime=self.remoteAt-self.app.
runtime.now()if waitTime>0 then ctx:sleep(waitTime,"Chờ giới hạn tần suất máy chủ")end ctx:check()self.world:refresh(true)assert(self.world.ready and self.world.remote,"Đường dẫn RemoteFunction hoặc Data của game không còn hợp lệ"
)self.remoteAt=self.app.runtime.now()+1 local result=self.world.remote:InvokeServer(command,...)ctx:check()return result end function Bridge.new(app)local self=setmetatable({app=
app,world=World.new(app),remoteAt=0,catalog={quests={},bossQuests={},boss={},materials={},travel={}},connection="Chưa kết nối"},Bridge)if not self.world.sea then return self end
self.definition={version=1,places=Profile.places,evidence=Bridge.evidence,catalog=self.catalog,methods={}}self:add("player.snapshot","read",function()return self.world:snapshot()
end,0.5)QuestActions.install(self)CombatActions.install(self)InventoryActions.install(self)HuntActions.install(self)SessionActions.install(self)SeaUnlockActions.install(self)self:
add("travel.inspect","read",function(payload)local sea=travelCommands[payload.id]if sea then local level=self.world:snapshot().level local required=sea==3 and 1500 or(sea==2 and
700 or 1)return{eligible=type(level)=="number"and level>=required,mode="transition",reason="Server còn kiểm tra nhiệm vụ mở Sea; không mua hoặc tự hoàn thành điều kiện"}end for _,
point in ipairs(self.catalog.travel)do if point.id==payload.id and point.position then return{eligible=true,mode="walk",position=point.position}end end return{eligible=false,
reason="Địa điểm không còn trong dữ liệu đã tải"}end,1)self:add("travel.arrived","read",function(payload)local sea=travelCommands[payload.id]if sea then return{arrived=self.world.
sea==sea}end local _,root=self.world:character()for _,point in ipairs(self.catalog.travel)do if point.id==payload.id and point.position then return{arrived=root~=nil and(root.
Position-point.position).Magnitude<=8}end end return{arrived=false}end,0.5)self:add("travel.transition","write",function(payload,ctx)assert(travelCommands[payload.id],"Sea không có trong giao thức"
)self:invoke(ctx,payload.id)return{accepted=true}end,10)self:add("race.inspect","read",function(payload,ctx)local beforeRace=self.world:snapshot().race local v3=self:invoke(ctx,"Wenlocktoad"
,"1")local v2=self:invoke(ctx,"Alchemist","1")local afterRace=self.world:snapshot().race self.world.raceVersion=beforeRace==afterRace and(v3==-2 and 3 or(v2==-2 and 2 or nil))or
nil self.world.raceVersionFor=afterRace self.raceReport={race=afterRace,v3=tostring(v3),v2=tostring(v2)}return{eligible=true,manual=true,automatic=false,currentVersion=self.world.
raceVersion,race=afterRace,version=payload.version,stepId="observe-npc-dialogue",stepLabel="Đối chiếu hội thoại NPC",revision=tostring(v3)..":"..tostring(v2),progress="V3: "..
tostring(v3).." • V2: "..tostring(v2),instructions="Đã đọc phản hồi NPC. Cần ghi nhận hội thoại/tiến độ hiện tại để triển khai bước tiếp theo; chưa tự nhận nhiệm vụ hoặc chi Beli. V4 còn phụ thuộc điều kiện và người chơi khác."
}end,12,12)self:refreshCatalog()return self end function Bridge:refreshCatalog()self.world:refresh(true)local boss,seen,travel={},{},{}local knownBoss={}for _,quest in ipairs(self
.catalog.bossQuests)do knownBoss[quest.target]=true end for _,enemy in ipairs(self.world.enemies)do if(enemy.boss or knownBoss[enemy.name])and not seen[enemy.name]then seen[enemy.
name]=true table.insert(boss,{id=enemy.name,label=enemy.name..(enemy.health>0 and" • đã xuất hiện"or" • hết HP")})end end for name in pairs(knownBoss)do if not seen[name]then seen[
name]=true table.insert(boss,{id=name,label=name.." • chưa thấy / có dữ liệu quest"})end end for _,item in ipairs(self.catalog.boss)do if not seen[item.id]then table.insert(boss,{
id=item.id,label=item.id.." • chưa thấy"})end end table.sort(boss,function(a,b)return a.id<b.id end)for _,point in ipairs(self.world.locations)do table.insert(travel,{id=point.id,
label="Sea "..self.world.sea.." / "..point.label,position=point.position})end for _,quest in ipairs(self.catalog.quests)do table.insert(travel,{id="npc:"..quest.id,label="NPC / "
..quest.label,position=quest.position})end for _,command in ipairs({"TravelMain","TravelDressrosa","TravelZou"})do table.insert(travel,{id=command,label="Chuyển Sea "..
travelCommands[command]})end self.catalog.boss,self.catalog.travel=boss,travel self.catalog.materials=MaterialCatalog.options(self.world.sea)end function Bridge:loadCatalog(ctx)
assert(self.definition,"PlaceId chưa có trong profile nguồn; không đoán game")for attempt=1,12 do self.world:refresh(true)if self.world.ready then break end self.connection=self.
world.reason.." ("..attempt.."/12)"ctx:sleep(0.5,self.connection)end assert(self.world.ready,self.world.reason)local quests=World.child(self.world.replicated,"Quests","ModuleScript"
)local guide=World.child(self.world.replicated,"GuideModule","ModuleScript")for _=1,10 do if quests and guide then break end ctx:sleep(0.5,"Chờ Quests / GuideModule tải vào phiên chơi"
)quests=World.child(self.world.replicated,"Quests","ModuleScript")guide=World.child(self.world.replicated,"GuideModule","ModuleScript")end assert(quests and guide,"Thiếu ModuleScript Quests / GuideModule; Auto Farm chưa kết nối. PvE/Travel có thể kiểm tra riêng."
)do assert(type(moduleRequire)=="function","Executor không cung cấp require cho ModuleScript của game; PvE/Travel vẫn có thể kiểm tra riêng")ctx:status("Kết nối","Đọc Quests + GuideModule của game"
,"","Không tải mã từ mạng")local questData=moduleRequire(quests);ctx:check()local guideData=moduleRequire(guide);ctx:check()assert(type(guideData)=="table"and type(guideData.Data)
=="table","GuideModule đổi cấu trúc")for attempt=1,12 do ctx:check()local list=guideData.Data.NPCList if type(list)=="table"then self.catalog.quests=Catalog.build(questData,list,
self.world.sea)self.catalog.bossQuests=Catalog.build(questData,list,self.world.sea,true)self.npcSchema={}for key,npc in pairs(list)do if#self.npcSchema>=8 then break end local
fields={}if type(npc)=="table"then for field,value in pairs(npc)do fields[tostring(field)]=typeof(value)end end table.insert(self.npcSchema,{key=tostring(key),fields=fields})end
end if#self.catalog.quests>0 and guideData.Data.Ready~=false then break end self.connection="Chờ vị trí NPC nhiệm vụ ("..attempt.."/12)"ctx:sleep(0.5,self.connection)end assert(#
self.catalog.quests>0,"Đọc được module nhưng không ghép được quest với vị trí NPC; mở Chẩn đoán để xem dữ liệu kết nối")assert(guideData.Data.Ready~=false,"GuideModule vẫn báo chưa tải xong sau thời hạn chờ; bật lại Kết nối khi game sẵn sàng"
)self.connection="Đã đọc "..#self.catalog.quests.." quest có vị trí NPC trong Sea "..self.world.sea end self:refreshCatalog()return self.connection end function Bridge:connect(ctx
)local ok,message=pcall(self.loadCatalog,self,ctx)if not ok then self.connection="Lỗi kết nối: "..tostring(message)error(self.connection,0)end return message end return Bridge end
__modules["game/CombatActions"]=function()local AttackInput=__require("combat/AttackInput")local CombatActions={}local categories={melee="Melee",sword="Sword",gun="Gun",fruit="Blox Fruit"
}function CombatActions.install(bridge)local app,world=bridge.app,bridge.world local damage={}bridge.attackInput=AttackInput.new(app)bridge:add("target.search","write",function(
payload,ctx)assert(payload.kind=="quest"or payload.kind=="boss"or payload.kind=="materials","Không hỗ trợ tìm spawn cho nhóm này")local names=assert(bridge:targetNames(payload),"Không có nhóm NPC phù hợp trong Sea này"
)world:refresh(true)for _,spawn in ipairs(world.spawns)do if table.find(names,spawn.name)then if spawn.distance<=10 then return{reached=true,reason="Đã tới spawn; chờ "..spawn.
name.." xuất hiện"}end ctx:status("Tìm mục tiêu",spawn.name,"","Đi tới EnemySpawns đã đọc từ game")local ok,reason,progressed=app.movement:go(ctx,spawn.position,8)return{reached=
ok,reason=reason or"Đã tới vùng spawn; sẽ đọc lại NPC",progressed=progressed==true}end end return{reached=false,reason="Chưa thấy NPC hoặc EnemySpawns khớp "..table.concat(names,", "
).."; không đoán tọa độ"}end,2,12)bridge:add("target.select","read",function(payload)world:refresh(true)local names=bridge:targetNames(payload)if not names then return{reason="Không có nhóm NPC phù hợp trong Sea này"
}end for _,enemy in ipairs(world.enemies)do if enemy.health>0 and(#names==0 or table.find(names,enemy.name))then return{id=enemy.id}end end return{reason="Chưa thấy "..(#names==0
and"NPC"or table.concat(names,", ")).." trong vùng đã tải; không coi là đã hạ"}end,1)bridge:add("target.inspect","read",function(payload)local model,human=world:target(payload.id)
if not model then damage[payload.id]=nil;return{exists=false}end return{exists=true,isNPC=true,alive=human.Health>0,health=human.Health,maxHealth=human.MaxHealth,label=model.Name}
end,0.4)bridge:add("combat.resolve","read",function(payload)local tools=world:tools()local selected for _,tool in ipairs(tools)do if payload.weapon~=""and tool.Name==payload.
weapon then selected=tool;break end end if not selected or payload.finishing then for _,tool in ipairs(tools)do if tool.ToolTip==categories[payload.category]then selected=tool;
break end end end if not selected then return{ready=false,reason="Chọn vũ khí hoặc mang Tool thuộc loại mastery đã chọn"}end if payload.finishing and selected.ToolTip~=categories[
payload.category]then return{ready=false,reason="Thiếu Tool đúng loại mastery cho đòn kết thúc"}end return{ready=selected.Enabled,tool=selected.Name,reason="Tool đang khóa kích hoạt"
}end,0.4)bridge:add("combat.approach","write",function(payload,ctx)if ctx.memory.sessionGuard then local ok,why=bridge:validateSessionTarget(ctx.memory.sessionGuard,payload.target
)if not ok then return{inRange=false,reason=why}end end local model,human,enemyRoot=world:target(payload.target)local _,root=world:character()if not model or human.Health<=0 or
not root or not enemyRoot then return{inRange=false,reason="Mục tiêu/nhân vật không còn sẵn sàng"}end local reach=app.config:get("combat.range")if(root.Position-enemyRoot.Position
).Magnitude>reach then local direction=root.Position-enemyRoot.Position local destination=enemyRoot.Position+direction.Unit*math.max(2,reach-1)local ok,why,progressed=app.movement
:go(ctx,destination,8)if not ok then return{inRange=false,reason=why,progressed=progressed==true}end end ctx:check()local _,currentRoot=world:character()local _,currentHuman,
currentEnemy=world:target(payload.target)if not currentRoot or not currentHuman or currentHuman.Health<=0 or not currentEnemy then return{inRange=false,reason="Mục tiêu đã đổi"}
end local close=(currentRoot.Position-currentEnemy.Position).Magnitude<=reach if close then local facing=Vector3.new(currentEnemy.Position.X,currentRoot.Position.Y,currentEnemy.
Position.Z)if(facing-currentRoot.Position).Magnitude>0.01 then currentRoot.CFrame=CFrame.lookAt(currentRoot.Position,facing)end end return{inRange=close,reason="Đang tiếp cận mục tiêu"
}end,0.5,12)bridge:add("combat.attack","write",function(payload,ctx)if ctx.memory.sessionGuard then local ok,why=bridge:validateSessionTarget(ctx.memory.sessionGuard,payload.
target)if not ok then return{accepted=false,retryable=true,reason=why}end end local model,human,enemyRoot=world:target(payload.target)local _,root=world:character()if not model or
human.Health<=0 or not root or not enemyRoot then return{accepted=false,retryable=true,reason="Mục tiêu không còn hợp lệ"}end if(root.Position-enemyRoot.Position).Magnitude>app.
config:get("combat.range")then return{accepted=false,retryable=true,reason="Mục tiêu đã ra khỏi tầm"}end local tool=app.player.Character:FindFirstChild(payload.tool)if not tool or
not tool:IsA("Tool")or not tool.Enabled then return{accepted=false,retryable=true,reason="Tool chưa sẵn sàng"}end local previous=damage[payload.target]if previous and(previous.
tool~=tool or previous.config~=app.config:get("combat.input"))then previous=nil end if previous and human.Health>=previous.health then previous.attempts+=1 else previous={health=
human.Health,attempts=0,mode=previous and previous.mode,modeIndex=previous and previous.modeIndex,tool=tool,config=app.config:get("combat.input")}end damage[payload.target]=
previous local configured=app.config:get("combat.input")local modes=bridge.attackInput:modes()previous.modeIndex=previous.modeIndex or 1 local mode=configured=="Auto"and modes[
previous.modeIndex]or configured if configured=="Auto"and previous.attempts>=(mode=="Tool"and 3 or 5)and modes[previous.modeIndex+1]then previous.modeIndex+=1 mode,previous.mode,
previous.attempts=modes[previous.modeIndex],modes[previous.modeIndex],0 if app.ui then app.ui:setHidden(true);app.ui:notify("Thử "..mode.."; mở menu để dừng hoặc xem lỗi.")end end
if previous.attempts>=5 then return{accepted=false,reason="5 lần "..mode.." không giảm HP. Đã dừng; đổi vũ khí hoặc xem Chẩn đoán. VirtualUser: "..(bridge.attackInput.available
and"có API, chưa chứng minh gây sát thương"or"không khả dụng")}end for id in pairs(damage)do if id~=payload.target then damage[id]=nil end end if bridge.watchQuestHit then bridge:
watchQuestHit(ctx,model,human)end local sent,inputError=pcall(bridge.attackInput.pulse,bridge.attackInput,ctx,tool,mode)ctx:check()bridge.combatReport={mode=mode,target=model.Name
,attempts=previous.attempts,inputError=not sent and tostring(inputError)or nil}if not sent then if configured=="Auto"and modes[previous.modeIndex+1]then previous.modeIndex+=1;
previous.attempts=0 if app.ui then app.ui:setHidden(true)end return{accepted=false,retryable=true,reason=mode.." bị từ chối; thử input kế tiếp: "..tostring(inputError)}end return{
accepted=false,reason=tostring(inputError)}end return{accepted=true,reason="Đã kích hoạt Tool; chỉ HP thực mới xác nhận tác dụng"}end,0.5)end return CombatActions end __modules["game/GuiScan"
]=function()local Scope=__require("core/Scope")local Scan={}Scan.__index=Scan Scan.batch=384 function Scan.new(root,match,excluded,now)local self=setmetatable({root=root,match=
match,excluded=excluded,now=now or os.clock,scope=Scope.new(),stack={{items={root},cursor=1}},seen={},matches={},pending={},queued={},scanned=0,lastWork=0,done=false,destroyed=
false},Scan)self.scope:connect(root.DescendantAdded,function(object)if self.destroyed or excluded(object)then return end if match(object)then self.matches[object]=true end if not
self.queued[object]then self.queued[object]=true table.insert(self.pending,object)self.done=false end end)self.scope:connect(root.DescendantRemoving,function(object)self.matches[
object]=nil end)return self end function Scan:step()if self.done or self.destroyed then self.lastWork=0;return end if#self.stack==0 and#self.pending>0 then self.stack={{items=self
.pending,cursor=1}}self.pending,self.queued,self.seen={},{},{}end local started,work=self.now(),0 while#self.stack>0 and work<Scan.batch and(work==0 or self.now()-started<0.004)do
work+=1 local cursor=self.stack[#self.stack]if cursor.cursor>#cursor.items then table.remove(self.stack)else local object=cursor.items[cursor.cursor]cursor.cursor+=1 if not self.
seen[object]and(object==self.root or object:IsDescendantOf(self.root))and not self.excluded(object)then self.seen[object]=true self.scanned+=1 if object~=self.root and self.match(
object)then self.matches[object]=true end local children=object:GetChildren()if#children>0 then table.insert(self.stack,{items=children,cursor=1})end end end end self.lastWork,
self.done=work,#self.stack==0 and#self.pending==0 if self.done then table.clear(self.seen)end end function Scan:results()local result={}for object in pairs(self.matches)do if
object:IsDescendantOf(self.root)and not self.excluded(object)and self.match(object)then table.insert(result,object)else self.matches[object]=nil end end return result end function
Scan:destroy()if self.destroyed then return end self.destroyed=true self.scope:close()table.clear(self.stack);table.clear(self.seen);table.clear(self.matches)table.clear(self.
pending);table.clear(self.queued)end return Scan end __modules["game/HuntActions"]=function()local Catalog=__require("game/QuestCatalog")local Materials=__require("game/MaterialCatalog"
)local Inventory=__require("game/InventoryActions")local Hunt={}function Hunt.install(bridge)local app,world=bridge.app,bridge.world function bridge:bossQuest(name)local level,
best=world:snapshot().level,nil for _,quest in ipairs(self.catalog.bossQuests)do if quest.target==name and type(level)=="number"and level>=quest.minLevel and(not best or quest.
minLevel>best.minLevel)then best=quest end end return best end function bridge:targetNames(payload)if payload.kind=="quest"then local quest=Catalog.findAny(self.catalog,payload.id
)return quest and{quest.target}or nil elseif payload.kind=="boss"then for _,item in ipairs(self.catalog.boss)do if item.id==payload.id then return{item.id}end end elseif payload.
kind=="materials"then return Materials.names(payload.id,world.sea)elseif payload.kind=="combat"then local name=app.config:get("combat.enemy")return name~=""and{name}or{}end return
nil end bridge:add("hunt.inspect","read",function(payload,ctx)if payload.kind=="materials"then local names=Materials.names(payload.id,world.sea)if not names then return{eligible=
false,reason="Nguyên liệu không có nguồn NPC đã đối chiếu trong Sea này"}end local inventory=bridge.inventorySnapshot if not inventory or app.runtime.now()-(bridge.inventoryAt or-
math.huge)>=4 then inventory=bridge:inventory(ctx)end return{eligible=true,questRequired=false,count=Inventory.quantity(inventory,payload.id),progress=table.concat(names,", ")}end
if payload.kind=="boss"and app.config:get("boss.quest")then local quest=bridge:bossQuest(payload.id)if not quest then return{eligible=false,reason="Chưa có quest boss phù hợp cấp từ Quests + GuideModule. Tắt nhận quest để chỉ săn boss."
}end local status=bridge.definition.methods["quest.inspect"].run({id=quest.id},ctx)if status.activeQuestId and status.activeQuestId~=quest.id then return{eligible=false,reason="Đang có quest khác; không tự bỏ để nhận quest boss"
}end return{eligible=status.eligible,reason=status.reason,questRequired=true,questActive=status.active and not status.completed,questId=quest.id,progress=tostring(status.progress
or 0).."/"..quest.count}end return{eligible=payload.kind=="combat"or payload.kind=="boss",questRequired=false,progress="Theo dõi NPC thật; chỉ xác nhận hạ khi đọc được HP = 0"}end
,2)bridge:add("hunt.acceptQuest","write",function(payload,ctx)assert(payload.kind=="boss"and app.config:get("boss.quest"),"Chưa bật nhận quest boss")local quest=assert(bridge:
bossQuest(payload.id),"Không có quest boss phù hợp cấp")local status=bridge.definition.methods["quest.inspect"].run({id=quest.id},ctx)if not status.eligible then return{accepted=
false,reason=status.reason}end return bridge.definition.methods["quest.accept"].run({id=quest.id},ctx)end,3,15)end return Hunt end __modules["game/InventoryActions"]=function()
local World=__require("game/ObservedWorld")local InventoryActions={}local statNames={melee="Melee",defense="Defense",sword="Sword",gun="Gun",fruit="Demon Fruit"}function
InventoryActions.quantity(items,name)local count=0 for _,item in pairs(items)do if item.Name==name then assert(World.number(item.Count)and item.Count>=0 and item.Count%1==0,"Inventory không trả Count hợp lệ cho "
..name.."; không suy đoán số lượng")count+=item.Count end end return count end function InventoryActions.install(bridge)local app,world=bridge.app,bridge.world local fruits={}
local function owns(tool)local parent=tool.Parent if not parent then return false end local pack,character=app.player:FindFirstChildOfClass("Backpack"),app.player.Character return(
pack~=nil and parent==pack)or(character~=nil and parent==character)end function bridge:inventory(ctx)local result=self:invoke(ctx,"getInventory")assert(type(result)=="table","getInventory không trả bảng; giao thức có thể đã đổi"
)for _,item in pairs(result)do assert(type(item)=="table"and type(item.Name)=="string","Inventory đổi cấu trúc; không suy đoán tên hoặc số lượng vật phẩm")end self.
inventorySnapshot=result self.inventoryAt=app.runtime.now()return result end local function countFruit(ctx,name)local result=0 for _,item in pairs(bridge:inventory(ctx))do if type(
item)=="table"and item.Name==name then assert(World.number(item.Count)and item.Count>=0 and item.Count%1==0,"Inventory không có Count đúng kiểu; không suy đoán số fruit đã cất")
result+=item.Count end end return result end bridge:add("inventory.inspect","read",function(_,ctx)return bridge:inventory(ctx)end,5)bridge:add("stats.inspect","read",function()
world:refresh()local points=World.value(world.data,"Points")assert(World.number(points)and points>=0 and points%1==0,"Data.Points không đúng kiểu")local limit=app.config:get("stats.cap"
)assert(limit>0,"Nhập giới hạn chỉ số đang hiển thị trong game ở mục Stats; không tự đoán cap")local values,room,revision={},{},{tostring(points)}local stats=World.child(world.
data,"Stats")for key,name in pairs(statNames)do local value=World.value(World.child(stats,name),"Level")assert(World.number(value)and value>=0 and value%1==0,"Thiếu Data.Stats."..
name..".Level")values[key],room[key]=value,math.max(0,limit-value)table.insert(revision,key.."="..value)end return{points=points,values=values,room=room,revision=table.concat(
revision,";")}end,1)bridge:add("stats.allocate","spend",function(payload,ctx)local points=World.value(world.data,"Points")local total=0 for key,count in pairs(payload.allocation)
do assert(statNames[key]and World.number(count)and count>=0 and count%1==0,"Sai phân bổ stat")total+=count end assert(total==payload.points and World.number(points)and points>=
total,"Điểm hiện tại đã đổi")local stats=World.child(world.data,"Stats")for _,key in ipairs({"melee","defense","sword","gun","fruit"})do local count=payload.allocation[key]or 0 if
count>0 then local node=World.child(stats,statNames[key])local before=World.value(node,"Level")assert(World.number(before)and before+count<=app.config:get("stats.cap"),"Vượt cap đã cấu hình"
)bridge:invoke(ctx,"AddPoint",statNames[key],count)for _=1,8 do if World.value(node,"Level")==before+count then break end ctx:sleep(0.15)end assert(World.value(node,"Level")==
before+count,"Stat chưa tăng đúng số điểm; đã dừng, không tự gửi lại")end end return{accepted=true}end,2,15,function(payload)return{category="stats",costs={Points=payload.points}}
end)bridge:add("fruit.scan","read",function()local found,result={},{}local containers={world.workspace}local pack=app.player:FindFirstChildOfClass("Backpack")if pack then table.
insert(containers,pack)end if app.player.Character then table.insert(containers,app.player.Character)end for _,container in ipairs(containers)do for _,item in ipairs(container:
GetChildren())do if#result>=100 then break end if item:IsA("Tool")and string.find(item.Name,"Fruit",1,true)then local id=world:id(item,"fruit")local original=item:GetAttribute("OriginalName"
)local record=fruits[id]or{tool=item,name=original,label=item.Name}fruits[id],found[id]=record,true local handle=World.child(item,"Handle","BasePart")table.insert(result,{id=id,
label=item.Name,canPickup=container==world.workspace and handle~=nil})end end end for id,record in pairs(fruits)do if not found[id]then if record.pending then table.insert(result,{
id=id,label=record.label,canPickup=false})else fruits[id]=nil end end end bridge.fruitSnapshot=result return result end,4)bridge:add("fruit.inspect","read",function(payload,ctx)
local record=assert(fruits[payload.id],"Fruit không còn trong bản ghi")local owned=owns(record.tool)if record.pending and not owned then local after=countFruit(ctx,record.name)if
after>=record.before+1 then record.stored=true;record.pending=false end end return{owned=owned,stored=record.stored==true,canStore=owned and type(record.name)=="string"and#record.
name>0}end,2)bridge:add("fruit.approach","write",function(payload,ctx)local record=assert(fruits[payload.id],"Fruit đã mất")local handle=World.child(record.tool,"Handle","BasePart"
)if not handle or record.tool.Parent~=world.workspace then return{inRange=false,reason="Fruit không còn trong thế giới"}end local ok,why,progressed=app.movement:go(ctx,handle.
Position,8)return{inRange=ok,reason=why,progressed=progressed==true}end,2,12)bridge:add("fruit.pickup","write",function(payload,ctx)local record=assert(fruits[payload.id],"Fruit đã mất"
)local handle=World.child(record.tool,"Handle","BasePart")if not handle or record.tool.Parent~=world.workspace then return{accepted=false,reason="Fruit không còn ở thế giới"}end
local _,root=world:character()if not root or(root.Position-handle.Position).Magnitude>5 then return{accepted=false,reason="Chưa tới fruit"}end ctx:sleep(0.5)return{accepted=owns(
record.tool),reason="Đã tới fruit nhưng game chưa chuyển Tool vào Backpack"}end,3,12)bridge:add("fruit.store","write",function(payload,ctx)local record=assert(fruits[payload.id],"Fruit đã mất"
)assert(type(record.name)=="string"and#record.name>0,"Thiếu OriginalName; không đoán mã fruit")assert(owns(record.tool),"Không sở hữu fruit này")record.before=countFruit(ctx,
record.name)ctx:check();record.pending=true bridge:invoke(ctx,"StoreFruit",record.name,record.tool)return{accepted=true,reason="Đã yêu cầu cất; chờ inventory xác nhận"}end,4,15)
end return InventoryActions end __modules["game/MaterialCatalog"]=function()local Catalog={}local common={[1]={"Pirate","Brute"},[2]={"Mercenary"},[3]={"Pirate Millionaire","Pistol Billionaire"
}}Catalog.rows={{id="Leather",seas=common},{id="Scrap Metal",seas=common},{id="Magma Ore",seas={[1]={"Military Soldier","Military Spy"},[2]={"Lava Pirate","Magma Ninja"}}},{id="Fish Tail"
,seas={[1]={"Fishman Warrior","Fishman Commando"},[3]={"Fishman Raider","Fishman Captain"}}},{id="Angel Wings",seas={[1]={"Royal Soldier","Royal Squad"}}},{id="Mystic Droplet",
seas={[2]={"Water Fighter"}}},{id="Vampire Fang",seas={[2]={"Vampire"}}},{id="Ectoplasm",seas={[2]={"Ship Deckhand","Ship Engineer","Ship Steward","Ship Officer"}}},{id="Gunpowder"
,seas={[3]={"Pistol Billionaire"}}},{id="Mini Tusk",seas={[3]={"Mythological Pirate"}}},{id="Dragon Scale",seas={[3]={"Dragon Crew Archer","Dragon Crew Warrior"}}},{id="Conjured Cocoa"
,seas={[3]={"Chocolate Bar Battler","Cocoa Warrior","Sweet Thief","Candy Rebel"}}},}function Catalog.names(id,sea)for _,row in ipairs(Catalog.rows)do if row.id==id then return row
.seas[sea]end end return nil end function Catalog.options(sea)local result={}for _,row in ipairs(Catalog.rows)do if row.seas[sea]then table.insert(result,{id=row.id,label=row.id.." / Sea "
..sea})end end return result end return Catalog end __modules["game/ObservedWorld"]=function()local Profile=__require("evidence/BloxProfile")local World={}World.__index=World
World.source=Profile.source function World.child(parent,name,class)if not parent then return nil end local found for _,item in ipairs(parent:GetChildren())do if item.Name==name
then if found then return nil end found=item end end if found and(not class or found:IsA(class))then return found end return nil end function World.path(parent,names)for _,name in
ipairs(names)do parent=World.child(parent,name);if not parent then return nil end end return parent end function World.value(parent,name)local item=World.child(parent,name)if not
item then return nil end if item:IsA("IntValue")or item:IsA("NumberValue")or item:IsA("StringValue")or item:IsA("BoolValue")then return item.Value end return nil end function
World.number(value)return type(value)=="number"and value==value and math.abs(value)<math.huge end function World.enemyName(name)return(tostring(name):gsub(" %pLv%. %d+%p",""):gsub(" %pBoss%p"
,""):gsub(" %pRaid Boss%p",""))end function World.new(app)local self=setmetatable({app=app,player=app.player,sea=Profile.places[game.PlaceId],objects={},ids=setmetatable({},{
__mode="k"}),serial=0,enemies={},locations={},spawns={},lastRefresh=-math.huge,ready=false,reason="Chưa nhận diện được phiên Blox Fruits"},World)if not self.sea then return self
end self.workspace=game:GetService("Workspace")self.replicated=game:GetService("ReplicatedStorage")self:refresh(true)return self end function World:id(object,prefix)local id=self.
ids[object]if not id then self.serial+=1 id=prefix..":"..self.serial self.ids[object]=id end self.objects[id]=object return id end function World:character()local character=self.
player.Character local humanoid=character and character:FindFirstChildOfClass("Humanoid")local root=humanoid and humanoid.RootPart if humanoid and humanoid.Health>0 and root and
root:IsA("BasePart")then return humanoid,root end return nil,nil end function World:tools()local result,containers={},{}local pack=self.player:FindFirstChildOfClass("Backpack")if
pack then table.insert(containers,pack)end if self.player.Character then table.insert(containers,self.player.Character)end for _,container in ipairs(containers)do for _,tool in
ipairs(container:GetChildren())do if tool:IsA("Tool")then table.insert(result,tool)end end end table.sort(result,function(a,b)return a.Name<b.Name end)return result end function
World:refresh(force)if not self.sea then return end local now=self.app.runtime.now()if not force and now-self.lastRefresh<2 then return end self.lastRefresh=now self.data=World.
child(self.player,"Data")self.enemyRoot=World.child(self.workspace,"Enemies")self.remote=World.path(self.replicated,{"Remotes","CommF_"})if self.remote and not self.remote:IsA("RemoteFunction"
)then self.remote=nil end local level=World.value(self.data,"Level")self.ready=World.number(level)and level>=1 self.reason=self.ready and"Đã đọc dữ liệu phiên chơi; chức năng mới chưa kiểm thử trên thiết bị"
or"Thiếu Data.Level đúng kiểu; hãy chờ game tải xong"self.enemies,self.locations,self.spawns={},{},{}local _,playerRoot=self:character()if self.enemyRoot then local players=game:
GetService("Players")for _,enemy in ipairs(self.enemyRoot:GetChildren())do if#self.enemies>=256 then break end if enemy:IsA("Model")and players:GetPlayerFromCharacter(enemy)==nil
then local human=enemy:FindFirstChildOfClass("Humanoid")local root=human and human.RootPart if human and root and root:IsA("BasePart")and World.number(human.Health)then table.
insert(self.enemies,{id=self:id(enemy,"npc"),name=World.enemyName(enemy.Name),label=enemy.Name,health=human.Health,maxHealth=human.MaxHealth,boss=string.find(enemy.Name,"[Boss]",1
,true)~=nil or string.find(enemy.Name,"[Raid Boss]",1,true)~=nil,distance=playerRoot and(root.Position-playerRoot.Position).Magnitude or math.huge})end end end end table.sort(self
.enemies,function(a,b)return a.distance<b.distance end)local spawns=World.path(self.workspace,{"_WorldOrigin","EnemySpawns"})if spawns then for _,part in ipairs(spawns:GetChildren(
))do if#self.spawns>=512 then break end if part:IsA("BasePart")then table.insert(self.spawns,{name=World.enemyName(part.Name),position=part.Position,distance=playerRoot and(part.
Position-playerRoot.Position).Magnitude or math.huge})end end end table.sort(self.spawns,function(a,b)return a.distance<b.distance end)local replicatedSpawns=World.child(self.
replicated,"FortBuilderReplicatedSpawnPositionsFolder")if replicatedSpawns then for _,part in ipairs(replicatedSpawns:GetChildren())do if#self.spawns>=1024 then break end if part:
IsA("BasePart")then table.insert(self.spawns,{name=World.enemyName(part.Name),position=part.Position,distance=playerRoot and(part.Position-playerRoot.Position).Magnitude or math.
huge})end end end table.sort(self.spawns,function(a,b)return a.distance<b.distance end)local locations=World.path(self.workspace,{"_WorldOrigin","Locations"})if locations then for
_,item in ipairs(locations:GetChildren())do if#self.locations>=180 then break end if item:IsA("BasePart")then table.insert(self.locations,{id=self:id(item,"location"),label=item.
Name,position=item.Position,sea=self.sea})end end end table.sort(self.locations,function(a,b)return a.label<b.label end)for id,object in pairs(self.objects)do if object.Parent==
nil then self.objects[id]=nil end end end function World:snapshot()self:refresh()if self.raceVersionFor~=World.value(self.data,"Race")then self.raceVersion=nil end local human,
root=self:character()return{sea=self.sea,level=World.value(self.data,"Level"),alive=human~=nil,race=World.value(self.data,"Race"),raceVersion=self.raceVersion,beli=World.value(
self.data,"Beli"),fragments=World.value(self.data,"Fragments"),health=human and human.Health or 0,maxHealth=human and human.MaxHealth or 0,position=root and root.Position or nil}
end function World:target(id)local model=self.objects[id]if not model or model.Parent~=self.enemyRoot or not model:IsA("Model")then return nil end if game:GetService("Players"):
GetPlayerFromCharacter(model)then return nil end local human=model:FindFirstChildOfClass("Humanoid")local root=human and human.RootPart if human and World.number(human.Health)then
return model,human,root and root:IsA("BasePart")and root or nil end return nil end return World end __modules["game/QuestActions"]=function()local World=__require("game/ObservedWorld"
)local Catalog=__require("game/QuestCatalog")local Scope=__require("core/Scope")local QuestUI=__require("game/QuestUI")local QuestActions={}function QuestActions.install(bridge)
local app,world=bridge.app,bridge.world bridge.questRuns={}bridge.questUI=QuestUI.new(bridge)local generation=0 local function panel(ctx)return bridge.questUI:read(ctx)end local
function observe()local view=panel()if not view.known then return end for id,run in pairs(bridge.questRuns)do local quest=Catalog.findAny(bridge.catalog,id)if quest then local
progress=Catalog.progress(view.text,quest)if view.visible and progress then run.seen=true run.uiFrame=view.frame run.progress=math.max(run.progress or 0,progress)if progress==
quest.count then run.fullProgress=true end end if run.seen and run.uiFrame==view.frame and not view.visible then run.disappeared=true end end end end function bridge:
bindQuestObserver(view)if self.questObserver then self.questObserver:close()end self.questObserver=Scope.new()view=view or panel()self.questFrame,self.questSources=view.frame,view
.sources if view.known then for _,source in ipairs(view.sources)do self.questObserver:connect(source.object:GetPropertyChangedSignal(source.property),observe)end end end local
function bindIfChanged(view)local old=bridge.questSources or{}local changed=not bridge.questObserver or#old~=#view.sources if not changed then for index,source in ipairs(view.
sources)do if old[index].object~=source.object or old[index].property~=source.property then changed=true;break end end end if changed then bridge:bindQuestObserver(view)end end
function bridge:releaseQuestObserver()local jobs=app.scheduler and app.scheduler.jobs if jobs and((jobs.farm and jobs.farm.enabled)or(jobs.boss and jobs.boss.enabled)or(jobs.
seaUnlock and jobs.seaUnlock.enabled))then return end if self.questObserver then self.questObserver:close()end if self.questHitScope then self.questHitScope:close();self.
questHitScope=nil end self.questObserver,self.questFrame,self.questSources=nil,nil,nil self.questUI:reset()end app.scope:add(function()if bridge.questObserver then bridge.
questObserver:close()end if bridge.questHitScope then bridge.questHitScope:close()end end)bridge:add("quest.active","read",function(_,ctx)local view=panel(ctx)if not view.known
then return{visible=true,unknown=true,reason=view.reason,code=view.code}end if not view.visible then return{visible=false}end local found for _,quest in ipairs(Catalog.all(bridge.
catalog))do if Catalog.progress(view.text,quest)~=nil then if found then return{visible=true,reason="Title khớp nhiều quest; chưa chọn được nhiệm vụ duy nhất"}end found=quest.id
end end if found and bridge.initialQuest and bridge.initialQuest.id==found then bridge.initialQuest.confirmed=true end return{visible=true,id=found,reason=not found and"Nhiệm vụ hiện tại không khớp catalog/title được hỗ trợ"
or nil}end,0.5)function bridge:watchQuestHit(ctx,model,human)observe()local view=panel()if not view.known or not view.visible then return end for id,run in pairs(self.questRuns)do
local quest=Catalog.findAny(self.catalog,id)if quest and World.enemyName(model.Name)==quest.target and Catalog.progress(view.text,quest)==quest.count-1 then if self.questHitScope
then self.questHitScope:close()end local hitScope=Scope.new()self.questHitScope=hitScope local started,baseline=app.runtime.now(),World.value(world.data,"Beli")local function
healthChanged()if ctx.cancelled or self.questRuns[id]~=run or human.Health>0 or app.runtime.now()-started>4 then return end local current=panel()if not current.known or current.
frame~=view.frame or(current.visible and Catalog.progress(current.text,quest)==nil)then return end run.finalDefeat,run.finalBeli,run.finalAt=true,baseline,app.runtime.now()
hitScope:close()end hitScope:connect(human:GetPropertyChangedSignal("Health"),healthChanged)end end end bridge:add("quest.inspect","read",function(payload,ctx)local quest=Catalog.
findAny(bridge.catalog,payload.id)assert(quest,"Nhiệm vụ không thuộc catalog của phiên chơi")local view=panel(ctx)bindIfChanged(view)if not view.known then return{eligible=false,
active=false,reason=view.reason,questId=quest.id}end observe()local progress,total=Catalog.progress(view.text,quest)local run=bridge.questRuns[quest.id]local active=view.visible
and progress~=nil if active and bridge.initialQuest and bridge.initialQuest.id==quest.id then bridge.initialQuest.confirmed=true end if active and(not run or run.rewardConfirmed)
then generation+=1 run={seen=true,progress=progress,generation=generation,baselineBeli=World.value(world.data,"Beli")}bridge.questRuns[quest.id]=run end if active then observe()
end local beli=World.value(world.data,"Beli")local witnessed=run and run.finalDefeat and app.runtime.now()-run.finalAt<=6 local baseline=witnessed and run.finalBeli or(run and run
.baselineBeli)local reward=run and run.uiFrame==view.frame and(run.fullProgress or witnessed)and run.disappeared and not view.visible and World.number(beli)and World.number(
baseline)and World.number(quest.rewardBeli)and quest.rewardBeli>0 and beli>=baseline+quest.rewardBeli if reward then run.rewardConfirmed=true end reward=run and run.
rewardConfirmed==true local uncertain=run and run.seen and not view.visible and not reward local level=world:snapshot().level local levelReady=active or(World.number(level)and
level>=quest.minLevel)return{eligible=not uncertain and levelReady,active=active,questId=quest.id,activeQuestId=view.visible and(active and quest.id or"other-visible-quest")or nil
,completed=reward==true,rewardClaimed=reward==true,claimRequired=false,progress=progress or(run and run.progress),total=total or quest.count,revision=run and run.generation or 0,
reason=uncertain and"Quest đã ẩn nhưng chưa đủ bằng chứng tiến độ + thưởng; dừng để đối soát"or(not levelReady and"Chưa đủ cấp cho nhiệm vụ này"or nil)}end,0.4)bridge:add("quest.approach"
,"write",function(payload,ctx)local quest=assert(Catalog.findAny(bridge.catalog,payload.id),"Quest không thuộc phiên này")local _,root=world:character()if not root then return{
inRange=false,reason="Chờ hồi sinh"}end if(root.Position-quest.position).Magnitude<=8 then return{inRange=true}end local ok,why,progressed=app.movement:go(ctx,quest.position,8)
return{inRange=ok,reason=why,progressed=progressed==true}end,1,12)bridge:add("quest.bootstrap","write",function(payload,ctx)if bridge.initialQuest then return{dispatched=true,id=
bridge.initialQuest.id,reason="Đã yêu cầu một lần; chỉ đọc lại kết quả"}end local quest=assert(Catalog.findAny(bridge.catalog,payload.id),"Quest không thuộc phiên này")local state
=world:snapshot()if state.sea~=quest.sea or not World.number(state.level)or state.level<quest.minLevel then return{dispatched=false,reason="Sea/cấp hiện tại không phù hợp nhiệm vụ"
}end local view=panel(ctx)if view.known or view.code~="missing-frame"then return{dispatched=false,reason=view.reason or"GUI đã thay đổi; đọc lại trước khi nhận quest"}end for _,
run in pairs(bridge.questRuns)do if not run.rewardConfirmed then return{dispatched=false,reason="Có nhiệm vụ trước chưa được đối soát; không nhận chồng"}end end ctx:check()local _
,root=world:character()if not root or(root.Position-quest.position).Magnitude>10 then return{dispatched=false,reason="Chưa tới NPC nhận nhiệm vụ"}end bridge.initialQuest={id=quest
.id,at=app.runtime.now(),sea=state.sea}generation+=1 bridge.questRuns[quest.id]={generation=generation,baselineBeli=World.value(world.data,"Beli"),seen=false,progress=0}bridge:
invoke(ctx,"StartQuest",quest.group,quest.index)return{dispatched=true,id=quest.id,reason="Đã gửi yêu cầu; chưa xác nhận nhận quest"}end,3,15)bridge:add("quest.accept","write",
function(payload,ctx)local quest=assert(Catalog.findAny(bridge.catalog,payload.id),"Quest không thuộc phiên này")local level=world:snapshot().level if not World.number(level)or
level<quest.minLevel then return{accepted=false,reason="Chưa đủ cấp nhận nhiệm vụ"}end local view=panel(ctx)if not view.known then return{accepted=false,reason=view.reason}end if
view.visible then return{accepted=Catalog.progress(view.text,quest)~=nil,reason="Đang có quest khác; không tự bỏ"}end if bridge.initialQuest and not bridge.initialQuest.confirmed
then return{accepted=false,reason="Yêu cầu quest đầu tiên chưa xác nhận; không gửi lại qua Auto Farm"}end local old=bridge.questRuns[quest.id]if old and old.seen and not old.
rewardConfirmed then return{accepted=false,reason="Nhiệm vụ trước chưa được xác nhận kết thúc; hãy đối soát"}end local _,root=world:character()if not root then return{accepted=
false,reason="Chờ hồi sinh"}end ctx:check()local _,currentRoot=world:character()if not currentRoot or(currentRoot.Position-quest.position).Magnitude>10 then return{accepted=false,
reason="Chưa tới NPC nhận nhiệm vụ"}end generation+=1 bridge.questRuns[quest.id]={generation=generation,baselineBeli=World.value(world.data,"Beli"),seen=false,progress=0}bridge:
invoke(ctx,"StartQuest",quest.group,quest.index)return{accepted=true,reason="Đã gửi StartQuest; reader sẽ xác nhận"}end,3,15)end return QuestActions end __modules["game/QuestCatalog"
]=function()local Catalog={}local excluded={BartiloQuest=true,CitizenQuest=true}function Catalog.build(quests,npcList,sea,bossOnly)assert(type(quests)=="table"and type(npcList)=="table"
,"Quests/GuideModule không đúng cấu trúc")local routes,result,ambiguous={},{},{}local function route(group,position)if type(group)~="string"or type(quests[group])~="table"then
return end if routes[group]and(routes[group]-position).Magnitude>1 then ambiguous[group]=true end routes[group]=position end for key,npc in pairs(npcList)do if type(npc)=="table"
then local position=npc.Position if typeof(position)=="CFrame"then position=position.Position end if typeof(position)=="Vector3"then route(key,position)for _,value in pairs(npc)do
route(value,position)end end end end for group,missions in pairs(quests)do if type(group)=="string"and not excluded[group]and not ambiguous[group]and routes[group]and type(
missions)=="table"then for index,mission in pairs(missions)do if type(index)=="number"and index>=1 and index%1==0 and type(mission)=="table"and type(mission.LevelReq)=="number"and
mission.LevelReq>=0 and mission.LevelReq<math.huge and type(mission.Task)=="table"and type(mission.Reward)=="table"then local target,count,tasks,conditional=nil,nil,0,false for _,
field in pairs(mission)do if type(field)=="function"then conditional=true end end for name,amount in pairs(mission.Task)do tasks+=1 if type(name)=="string"and type(amount)=="number"
and((bossOnly==true and amount==1)or(not bossOnly and amount>1))and amount%1==0 and amount<math.huge then target,count=name,amount end end if tasks==1 and target and not
conditional then table.insert(result,{id=group..":"..index,group=group,index=index,label=tostring(mission.Name or target),target=target,count=count,sea=sea,minLevel=mission.
LevelReq,maxLevel=math.huge,position=routes[group],rewardBeli=mission.Reward.Beli,bossQuest=bossOnly==true,evidence="Live Quests + GuideModule.Data.NPCList; single-target tasks, no functional conditions"
})end end end end end table.sort(result,function(a,b)if a.minLevel==b.minLevel then return a.id<b.id end return a.minLevel<b.minLevel end)for i,quest in ipairs(result)do for j=i+1
,#result do if result[j].minLevel>quest.minLevel then quest.maxLevel=result[j].minLevel-1;break end end end return result end function Catalog.all(catalog)local result={}for _,
list in ipairs({catalog.quests or{},catalog.bossQuests or{}})do for _,quest in ipairs(list)do table.insert(result,quest)end end return result end function Catalog.findAny(catalog,
id)return Catalog.find(catalog.quests,id)or Catalog.find(catalog.bossQuests,id)end function Catalog.find(catalog,id)for _,quest in ipairs(catalog or{})do if quest.id==id then
return quest end end return nil end function Catalog.progress(text,quest)if type(text)~="string"then return nil end local clean=string.lower(text:gsub("<[^>]->","")):gsub("%s+"," "
)local matched=false for _,value in ipairs({quest.target,quest.label or quest.target})do local name=string.lower(value):gsub("%s+"," ")local variants={name,name.."s",name.."es"}if
name:match("[^aeiou]y$")then table.insert(variants,name:sub(1,-2).."ies")end for _,variant in ipairs(variants)do local escaped=variant:gsub("([^%w])","%%%1")if clean:find("%f[%w]"
..escaped.."%f[%W]")then matched=true;break end end if matched then break end end if not matched then return nil end local current,total=clean:match("(%d+)%s*/%s*(%d+)")current,
total=tonumber(current),tonumber(total)if not current or total~=quest.count or current>total then return nil end return current,total end return Catalog end __modules["game/QuestUI"
]=function()local World=__require("game/ObservedWorld")local Catalog=__require("game/QuestCatalog")local GuiScan=__require("game/GuiScan")local Reader={}Reader.__index=Reader
local function path(object,root)local parts={}for _=1,40 do if not object then break end table.insert(parts,1,object.Name)if object==root then break end object=object.Parent end
return table.concat(parts,"/")end local function visibleTo(object,root)for _=1,40 do if object==root then return true end if not object then return false end if object:IsA("GuiObject"
)and object.Visible==false then return false end if object:IsA("ScreenGui")and object.Enabled==false then return false end object=object.Parent end return false end local function
texts(object)return object:IsA("TextLabel")or object:IsA("TextButton")end function Reader.new(bridge)local self=setmetatable({bridge=bridge,report={},scans={}},Reader)bridge.app.
scope:add(function()self:reset()end)return self end function Reader:reset()for _,index in pairs(self.scans)do index:destroy()end self.scans,self.root,self.frame={},nil,nil end
function Reader:scan(kind,root,match,ctx)local app=self.bridge.app local index=self.scans[kind]if not index or index.root~=root then if index then index:destroy()end index=GuiScan
.new(root,match,function(object)local own=app.ui and app.ui.gui while object do if object==own or object.Name=="ALL_CHEAT_BF"then return true end if object==root then break end
object=object.Parent end return false end,app.runtime.now)self.scans[kind]=index end repeat if ctx then ctx:check()end index:step()if index.done or not ctx then break end ctx:
sleep(0.01,"Đang đọc GUI theo đợt: "..index.scanned.." đối tượng")until index.destroyed return index:results(),index.done and not index.destroyed,index.scanned end function Reader
:title(frame,ctx,report)if self.frame~=frame then if self.scans.title then self.scans.title:destroy();self.scans.title=nil end self.frame=frame end local exact=World.path(frame,{"Container"
,"QuestTitle","Title"})if exact and texts(exact)then return exact,"legacy-title"end local nodes,done,scanned=self:scan("title",frame,texts,ctx)report.titleScanned,report.
titleScanDone=scanned,done if not done then return nil,"Đang đọc nội dung Quest theo đợt: "..scanned.." đối tượng",true end local named,matched={},{}for _,node in ipairs(nodes)do
if texts(node)and visibleTo(node,frame)then if node.Name=="Title"then local ancestor=node.Parent while ancestor and ancestor~=frame do if ancestor.Name=="QuestTitle"then table.
insert(named,node);break end ancestor=ancestor.Parent end end if node.Text:match("%d+%s*/%s*%d+")then for _,quest in ipairs(Catalog.all(self.bridge.catalog))do if Catalog.progress(
node.Text,quest)~=nil then table.insert(matched,node);break end end end end end if#named==1 then return named[1],"observed-title-role"end if#named>1 then return nil,"Nhiều Title trong QuestTitle; chưa chọn được duy nhất"
end if#matched==1 then return matched[1],"observed-quest-text"end return nil,#matched>1 and"Nhiều dòng cùng khớp quest; cần đối chiếu GUI"or"Khung Quest đã có nhưng chữ nhiệm vụ chưa tải/không nhận diện được"
end function Reader:read(ctx)local app=self.bridge.app local root=app.player:FindFirstChildOfClass("PlayerGui")if self.root~=root then self:reset();self.root=root end local report
={known=false,state="unknown",roots={},candidates={}}self.report=report local function unknown(reason,pending,code)self.report=report report.reason=reason report.code=code report.
pending=pending==true return{known=false,pending=pending==true,reason=reason,code=code,sources={}}end if not root then return unknown("Chờ PlayerGui hiện tại tải sau khi vào game/hồi sinh"
)end report.root=path(root,root)for i,node in ipairs(root:GetChildren())do if i>16 then break end table.insert(report.roots,{name=node.Name,class=node.ClassName})end local frame=
World.path(root,{"Main","Quest"})if frame and not frame:IsA("GuiObject")then frame=nil end local source="legacy-frame"if not frame then local nodes,done,scanned=self:scan("frames"
,root,function(node)return node.Name=="Quest"and node:IsA("GuiObject")end,ctx)report.scanned,report.scanDone=scanned,done local shown,usable={},{}for _,node in ipairs(nodes)do if
node.Name=="Quest"and node:IsA("GuiObject")then if#report.candidates<12 then table.insert(report.candidates,path(node,root))end if visibleTo(node.Parent,root)then table.insert(
usable,node)if node.Visible then table.insert(shown,node)end end end end if not done then return unknown("Đang quét GUI theo đợt: "..scanned.." đối tượng; sẽ tiếp tục từ vị trí đang đọc"
,true)end if#shown==1 then frame=shown[1]elseif#shown==0 and#usable==1 then frame=usable[1]elseif#usable>1 then return unknown("Có nhiều khung Quest; không tự chọn hoặc gửi nhận quest"
)end if not frame then return unknown("Chưa tìm thấy khung Quest. Nếu chưa nhận nhiệm vụ, bấm Nhận quest đầu tiên & Farm ở đầu tab Farm. Nút riêng chỉ gửi một lần rồi đợi xác nhận; hoặc nhận quest thủ công tại NPC dấu hỏi."
,false,"missing-frame")end source="observed-Quest-frame"end report.frame=path(frame,root)if not visibleTo(frame.Parent,root)then return unknown("HUD chứa Quest đang ẩn/tắt; mở lại HUD để đọc nhiệm vụ, không coi là hoàn thành"
)end local title,titleSource,pending=self:title(frame,ctx,report)if frame.Visible and not title then return unknown(titleSource,pending)end if frame.Visible and not visibleTo(
title,frame)then return unknown("Phần chữ nhiệm vụ đang ẩn; chờ giao diện tải xong")end local sources,seen={},{}local function watchChain(object)while object and object~=root do
if not seen[object]then seen[object]=true table.insert(sources,{object=object,property="Parent"})if object:IsA("GuiObject")then table.insert(sources,{object=object,property="Visible"
})end if object:IsA("ScreenGui")then table.insert(sources,{object=object,property="Enabled"})end end object=object.Parent end end watchChain(frame);watchChain(title)if title then
table.insert(sources,{object=title,property="Text"})end report.known,report.visible,report.state=true,frame.Visible,frame.Visible and"active-panel"or"inactive-panel"report.title,
report.text=title and path(title,root),title and string.sub(title.Text,1,180)report.method=source.."/"..(title and titleSource or"lazy-title")report.reason=frame.Visible and"Đã đọc khung/chữ từ giao diện hiện tại"
or"Đã thấy khung Quest ẩn; không bắt buộc Title tạo sẵn"self.report=report return{known=true,frame=frame,title=title,text=title and title.Text or"",visible=frame.Visible,sources=
sources,reason=report.reason}end function Reader:diagnose(ctx)self:read(ctx)local report=self.report report.widgets,report.widgetLimit={},60 local root=self.bridge.app.player:
FindFirstChildOfClass("PlayerGui")if not root then return report end local own=self.bridge.app.ui and self.bridge.app.ui.gui local matches,recorded=0,{}local scan=GuiScan.new(root
,function(node)if not texts(node)then return false end local text=string.sub(node.Text,1,240)local location=path(node,root)local name,words=string.lower(location),string.lower(
text)local relevant=name:find("quest",1,true)or name:find("mission",1,true)or words:find("quest",1,true)or words:find("nhiệm vụ",1,true)or words:find("defeat",1,true)or text:match("%d+%s*/%s*%d+"
)if relevant and not recorded[node]then recorded[node]=true matches+=1 if#report.widgets<report.widgetLimit then table.insert(report.widgets,{path=location,class=node.ClassName,
text=text,visible=visibleTo(node,root),parentClass=node.Parent and node.Parent.ClassName})end end return false end,function(node)while node and node~=root do if node==own or node.
Name=="ALL_CHEAT_BF"or node:IsA("TextBox")then return true end node=node.Parent end return false end,self.bridge.app.runtime.now)ctx.scope:add(function()scan:destroy()end)repeat
ctx:check()assert(root.Parent==self.bridge.app.player,"PlayerGui thay đổi giữa lúc chẩn đoán; kiểm tra lại")scan:step()if not scan.done then ctx:sleep(0.01,"Đọc bằng chứng GUI: "
..scan.scanned.." đối tượng")end until scan.done report.widgetScanned,report.widgetScanDone,report.widgetMatches=scan.scanned,true,matches report.widgetsTruncated=matches>report.
widgetLimit report.note="Ứng viên chẩn đoán, chưa xác nhận là khung nhiệm vụ; không gọi remote."scan:destroy()return report end return Reader end __modules["game/SeaUnlockActions"
]=function()local World=__require("game/ObservedWorld")local Catalog=__require("game/QuestCatalog")local Routes=__require("game/SeaUnlockRoutes")local Unlock={}function Unlock.
install(bridge)local world=bridge.world local function enemy(name,fallback)for _,row in ipairs(world.enemies)do if row.name==name and row.health>0 then return row.id,nil end end
for _,spawn in ipairs(world.spawns)do if spawn.name==name then return nil,spawn.position end end return nil,fallback end local function combat(step,name,fallback)local target,
position=enemy(name,fallback)return{eligible=true,step=step,targetId=target,position=position,label="Săn "..name,reason=target and"Đã thấy NPC; tiến độ do server xác nhận"or"Chờ "
..name.." xuất hiện; không coi mất mục tiêu là đã hạ"}end local function read(ctx)world:refresh(true)local snapshot=world:snapshot()if world.sea==3 then return{eligible=true,
completed=true,step="arrived",label="Đang ở Sea 3"}end local required=world.sea==1 and 700 or 1500 if not World.number(snapshot.level)or snapshot.level<required then return{
eligible=false,step="level",label="Cần LV "..required,reason="Tiếp tục farm level trước khi mở Sea kế tiếp"}end if world.sea==1 then local result=bridge:invoke(ctx,"DressrosaQuestProgress"
)assert(type(result)=="table"and type(result.UsedKey)=="boolean"and type(result.KilledIceBoss)=="boolean","DressrosaQuestProgress thiếu UsedKey/KilledIceBoss đúng kiểu; không đoán bước mở Sea"
)if result.KilledIceBoss then return{eligible=true,step="travel2",action="travel2",label="Server xác nhận Ice Admiral; chuyển Sea 2"}end local door=World.path(world.workspace,{"Map"
,"Ice","Door"})if not result.UsedKey then local key for _,tool in ipairs(world:tools())do if tool.Name=="Key"then key=tool;break end end if not key then return{eligible=true,step="detective"
,action="detective",position=Routes.position("detective"),label="Gặp Detective nhận Key"}end if not door or not door:IsA("BasePart")then return{eligible=false,step="door",label="Đã có Key"
,reason="Chưa tải Map.Ice.Door đúng kiểu; không đoán vị trí cửa"}end return{eligible=true,step="door",equip="Key",position=door.Position,label="Trang bị Key, tới cửa",reason="Chờ server xác nhận UsedKey; không sửa cửa"
}end return combat("ice","Ice Admiral",door and door:IsA("BasePart")and door.Position or nil)end local bartilo=bridge:invoke(ctx,"BartiloQuestProgress","Bartilo")assert(type(
bartilo)=="number"and bartilo%1==0 and bartilo>=0 and bartilo<=3,"Mã Bartilo chưa được nhận diện; không tiếp tục chuỗi mở Sea")if bartilo==0 then local view=bridge.questUI:read(
ctx)if not view.known then return{eligible=false,step="bartilo",reason=view.reason}end if view.visible then local count=Catalog.progress(view.text,{target="Swan Pirate",label="Swan Pirates"
,count=50})if count==nil then return{eligible=false,step="bartilo",reason="Đang có quest khác; hoàn tất hoặc bỏ thủ công trước khi nhận Bartilo"}end local result=combat("pirates","Swan Pirate"
,Routes.position("pirates"))result.progress=count.."/50";return result end return{eligible=true,step="bartilo",action="bartilo",position=Routes.position("bartilo"),label="Nhận quest Bartilo"
}elseif bartilo==1 then return combat("jeremy","Jeremy",Routes.position("jeremy"))elseif bartilo==2 then return{eligible=true,manual=true,step="puzzle",label="Puzzle Bartilo",
reason="Cần bạn giải puzzle cứu tù nhân ở Colosseum. Script chờ BartiloQuestProgress = 3; chưa có dữ liệu xác minh từng ô puzzle."}end local unlocked=bridge:invoke(ctx,"GetUnlockables"
)assert(type(unlocked)=="table","GetUnlockables không trả bảng")if unlocked.FlamingoAccess~=true and not World.number(unlocked.FlamingoAccess)then return{eligible=true,manual=true
,step="trevor",label="Quyền gặp Don Swan",reason="Cần bạn hoàn tất yêu cầu của Trevor. Không tự nộp fruit/tiêu vật phẩm; sẽ đọc lại FlamingoAccess."}end local progress=bridge:
invoke(ctx,"ZQuestProgress","Check")assert(World.number(progress)and progress%1==0,"ZQuestProgress Check đổi kiểu; chưa thể xác nhận bước")if progress==1 then return{eligible=true
,step="travel3",action="travel3",label="Server xác nhận ZQuest; chuyển Sea 3"}end if progress==0 then local id=enemy("rip_indra")if id then return{eligible=true,step="indra",
targetId=id,label="Săn rip_indra nhiệm vụ"}end return{eligible=true,step="begin",action="begin",position=Routes.position("king"),label="Gặp King Red Head bắt đầu thử thách"}end
local result=combat("swan","Don Swan",Routes.position("swan"))result.progress="ZQuest Check: "..progress return result end bridge:add("seaUnlock.inspect","read",function(_,ctx)
local state=read(ctx)bridge.seaUnlockReport={sea=world.sea,step=state.step,label=state.label,reason=state.reason,manual=state.manual==true,action=state.action,targetId=state.
targetId,progress=state.progress,completed=state.completed==true}return state end,2,12)bridge:add("seaUnlock.action","write",function(payload,ctx)local state=read(ctx)if not state
.eligible or state.manual or state.action~=payload.action then return{accepted=false,reason=state.reason or"Tiến độ mở Sea đã đổi; cần đọc lại"}end if state.position then local _,
root=world:character()if not root or(root.Position-state.position).Magnitude>10 then return{accepted=false,reason="Chưa tới NPC nhiệm vụ mở Sea"}end end if state.action=="detective"
then bridge:invoke(ctx,"DressrosaQuestProgress","Detective")elseif state.action=="bartilo"then bridge:invoke(ctx,"StartQuest","BartiloQuest",1)elseif state.action=="begin"then
bridge:invoke(ctx,"ZQuestProgress","Begin")elseif state.action=="travel2"then bridge:invoke(ctx,"TravelDressrosa")elseif state.action=="travel3"then bridge:invoke(ctx,"TravelZou")
else return{accepted=false,reason="Chưa có hành động cho bước này"}end return{accepted=true,reason="Đã gửi một lần; chưa xác nhận hoàn thành/chuyển Sea"}end,3,15)end return Unlock
end __modules["game/SeaUnlockRoutes"]=function()local Routes={}function Routes.position(id)local positions={detective={4851.8720703125,5.6514348983765,718.47094726563},bartilo={-
456.28952,73.0200958,299.895966},pirates={932.624451,156.106079,1180.27466},jeremy={2099.88159,448.931,648.997375},king={-1926.3221435547,12.819851875305,1738.3092041016},swan={
2288.802,15.1870775,863.034607},}local point=positions[id]return point and Vector3.new(point[1],point[2],point[3])or nil end return Routes end __modules["game/SessionActions"]=
function()local World=__require("game/ObservedWorld")local Sessions={}local seaTargets={"Terrorshark","Shark","Piranha","Fish Crew Member"}function Sessions.install(bridge)local
app,world=bridge.app,bridge.world local function report(state)return{eligible=state.eligible,reason=state.reason,progress=state.progress,targetId=state.targetId,moving=state.
position~=nil,victoryConfirmed=false}end bridge.catalog.raid={{id="current",label="Raid đã tham gia / loại do bạn chọn trong game"}}bridge.catalog.events={}for _,name in ipairs(
seaTargets)do table.insert(bridge.catalog.events,{id=name,label=name.." / Sea 3"})end local function raid()world:refresh(true)if world.sea~=2 and world.sea~=3 then return{eligible
=false,reason="Hỗ trợ raid cần Sea 2 hoặc Sea 3"}end local timer=World.path(app.playerGui,{"Main","Timer"})if not timer or not timer:IsA("GuiObject")then return{eligible=false,
reason="Không đọc được Main.Timer đúng kiểu"}end if not timer.Visible then return{eligible=false,reason=bridge.raidWasActive and"Timer đã ẩn; chưa xác nhận thắng/thua hoặc thưởng. Chờ bạn bắt đầu raid tiếp."
or"Chưa có raid đang chạy. Chọn loại, chuẩn bị chip và bắt đầu trong game trước."}end bridge.raidWasActive=true local _,root=world:character()if not root then return{eligible=
false,reason="Chờ hồi sinh"}end local selected,stage,counts=nil,0,{}for _,location in ipairs(world.locations)do local number=tonumber(location.label:match("^Island ([1-5])$"))if
number and(root.Position-location.position).Magnitude<=4500 then counts[number]=(counts[number]or 0)+1 if number>stage then stage,selected=number,location end end end if not
selected then return{eligible=false,reason="Timer đang chạy nhưng chưa tải được Island 1..5 ở gần nhân vật"}end if counts[stage]>1 then return{eligible=false,reason="Có nhiều đảo raid trùng tên trong phạm vi; không tự chọn phiên"
}end local range=app.config:get("raid.range")local allowed={}for _,enemy in ipairs(world.enemies)do local _,human,enemyRoot=world:target(enemy.id)if human and human.Health>0 and
enemyRoot and enemy.distance<=range and(enemyRoot.Position-selected.position).Magnitude<=range then table.insert(allowed,enemy.id)end end local target=allowed[1]local distance=(
root.Position-selected.position).Magnitude return{eligible=true,automatic=true,localWork=true,targetId=target,allowedTargets=allowed,position=not target and distance>12 and
selected.position or nil,progress="Đảo "..stage.."/5"..(timer:IsA("TextLabel")and" • "..timer.Text or""),reason=target and"NPC PvE trong phạm vi đảo"or(distance>12 and"Đang tới đảo đã quan sát"
or"Chờ NPC hoặc đảo tiếp theo; chưa xác nhận hoàn thành")}end local function event(id)world:refresh(true)if world.sea~=3 then return{eligible=false,reason="Nhóm NPC biển này chỉ được đối chiếu cho Sea 3"
}end if not table.find(seaTargets,id)then return{eligible=false,reason="Chưa có bộ xử lý sự kiện được chọn"}end local allowed,first={},nil for _,enemy in ipairs(world.enemies)do
if enemy.name==id and enemy.health>0 and enemy.distance<=app.config:get("events.range")then first=first or enemy;table.insert(allowed,enemy.id)end end if first then return{
eligible=true,automatic=true,localWork=true,targetId=first.id,allowedTargets=allowed,progress=tostring(first.health).."/"..tostring(first.maxHealth),reason="Đã thấy đúng NPC trong phạm vi"
}end return{eligible=false,reason="Chưa thấy "..id.." còn sống trong phạm vi. Cần tự tới vùng sự kiện; chưa có tự lái thuyền."}end bridge:add("raid.inspect","read",function(
payload)assert(payload.id=="current","Chưa hỗ trợ chọn/mua raid qua script")local result=raid();bridge.raidReport=report(result);return result end,1)bridge:add("event.inspect","read"
,function(payload)local result=event(payload.id);bridge.eventReport=report(result);return result end,1)function bridge:validateSessionTarget(guard,targetId)local state=guard.kind
=="raid"and raid()or event(guard.id)return state.eligible==true and table.find(state.allowedTargets or{},targetId)~=nil,state.eligible and"Mục tiêu đã rời phạm vi hoặc hết HP; đọc lại phiên"
or state.reason end end return Sessions end __modules["movement/Movement"]=function()local Movement={}Movement.__index=Movement function Movement.new(player,pathfinding,config,
runtime)return setmetatable({player=player,pathfinding=pathfinding,config=config,now=runtime and runtime.now or os.clock},Movement)end function Movement:result(humanoid,root,
position,initial,reason)local currentHuman,currentRoot=self:character()if currentHuman~=humanoid or currentRoot~=root then return false,"Nhân vật chết/đổi",false end local
remaining=(root.Position-position).Magnitude local progressed=initial-remaining>=1 if remaining<=4 then return true,"Đã đọc vị trí tới đích",progressed end return false,(reason or"Đang tiếp tục di chuyển"
).." • còn "..math.floor(remaining).." stud",progressed end function Movement:go(ctx,position,timeout)if not self.config or self.config:get("travel.mode")~="Tween"then return self
:walk(ctx,position,timeout)end assert(typeof(position)=="Vector3","Đích di chuyển phải được đọc từ game")local humanoid,root,reason=self:character()if not root then return false,
reason end local distance=(position-root.Position).Magnitude if distance<=3 then return true end local speed=self.config:get("travel.speed")local duration=math.min(distance/speed,
timeout)local endPosition=root.Position+(position-root.Position).Unit*math.min(distance,speed*duration)local tween=game:GetService("TweenService"):Create(root,TweenInfo.new(
duration,Enum.EasingStyle.Linear),{CFrame=CFrame.new(endPosition)})local done=false ctx.scope:add(function()tween:Cancel();tween:Destroy()end)ctx.scope:connect(tween.Completed,
function()done=true end)ctx:check();tween:Play()local started=self.now()while not done and self.now()-started<=duration+1 do if self.player.Character~=humanoid.Parent or humanoid.
Health<=0 then return false,"Nhân vật chết/đổi"end ctx:sleep(0.1)end ctx:check()return self:result(humanoid,root,position,distance,"Chưa tới đích hoặc server đã điều chỉnh vị trí"
)end function Movement:character()local character=self.player.Character local humanoid=character and character:FindFirstChildOfClass("Humanoid")local root=humanoid and humanoid.
RootPart if not humanoid or humanoid.Health<=0 or not root or not root:IsA("BasePart")then return nil,nil,"Chờ hồi sinh/nhân vật sẵn sàng"end return humanoid,root end function
Movement:walk(ctx,position,timeout)assert(typeof(position)=="Vector3","Đích phải là Vector3 lấy từ adapter xác thực")local humanoid,root,reason=self:character()if not humanoid
then return false,reason end local distance=(root.Position-position).Magnitude if distance<=3 then return true,"Đã ở tại đích",false end local cancelled=false ctx.scope:add(
function()cancelled=true pcall(function()if humanoid.Parent and root.Parent then humanoid:MoveTo(root.Position)end end)end)local path=self.pathfinding:CreatePath({AgentCanJump=
true})ctx.scope:add(function()path:Destroy()end)path:ComputeAsync(root.Position,position)ctx:check()if path.Status~=Enum.PathStatus.Success then return false,"Không có đường đi; cần route/transport xác thực"
,false end local started=self.now()for _,waypoint in ipairs(path:GetWaypoints())do ctx:check()if self.now()-started>=timeout then return self:result(humanoid,root,position,
distance,"Hết thời gian cho đoạn đi bộ này")end if waypoint.Action==Enum.PathWaypointAction.Jump then humanoid.Jump=true end humanoid:MoveTo(waypoint.Position)local legStart,
refresh=self.now(),self.now()while(root.Position-waypoint.Position).Magnitude>3 do if cancelled or humanoid.Health<=0 or self.player.Character~=humanoid.Parent then return false,"Nhân vật chết/đổi"
end if self.now()-started>timeout or self.now()-legStart>7 then return self:result(humanoid,root,position,distance,"Hết thời gian đi bộ/đường bị chặn")end if self.now()-refresh>3
then humanoid:MoveTo(waypoint.Position);refresh=self.now()end ctx:sleep(0.1)end end ctx:check()return self:result(humanoid,root,position,distance,"Đã hết waypoint nhưng chưa tới đích"
)end return Movement end __modules["platform/BootReport"]=function()local GuiHost=__require("platform/GuiHost")local BootReport={}function BootReport.show(env,message)local player
=game:GetService("Players").LocalPlayer local parent=player and player:FindFirstChildOfClass("PlayerGui")local gui=Instance.new("ScreenGui")local connections={}local handle={gui=
gui}function handle:destroy()for _,connection in ipairs(connections)do connection:Disconnect()end table.clear(connections)gui:Destroy()end local function make(class,props)local
instance=Instance.new(class)instance.Parent=gui for key,value in pairs(props)do instance[key]=value end return instance end local ok,reason=pcall(function()gui.Name,gui.
ResetOnSpawn,gui.DisplayOrder="BF_Toolkit_BootError",false,10000 local panel=make("Frame",{Size=UDim2.fromScale(0.94,0.72),Position=UDim2.fromScale(0.03,0.14),BackgroundColor3=
Color3.fromRGB(20,25,35),BorderSizePixel=0})local title=make("TextLabel",{Size=UDim2.new(1,-16,0,36),Position=UDim2.fromOffset(8,4),BackgroundTransparency=1,Text="BF 0.5.5 | LOI KHOI DONG"
,TextSize=16,TextColor3=Color3.fromRGB(255,150,140),TextWrapped=true})title.Parent=panel local box=make("TextBox",{Position=UDim2.fromOffset(8,44),Size=UDim2.new(1,-16,1,-96),
BackgroundColor3=Color3.fromRGB(30,36,48),TextColor3=Color3.fromRGB(245,245,245),Text=string.sub(message,1,12000),TextSize=13,TextWrapped=true,MultiLine=true,ClearTextOnFocus=
false,TextEditable=false,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top})box.Parent=panel local copy=make("TextButton",{Position=UDim2.new(0,8,1,-
44),Size=UDim2.new(0.5,-12,0,36),Text="Copy loi",TextSize=14})copy.Parent=panel local close=make("TextButton",{Position=UDim2.new(0.5,4,1,-44),Size=UDim2.new(0.5,-12,0,36),Text="Dong"
,TextSize=14})close.Parent=panel table.insert(connections,copy.Activated:Connect(function()local copied=type(env.setclipboard)=="function"and pcall(env.setclipboard,message)copy.
Text=copied and"Da copy"or"Khong co clipboard"end))table.insert(connections,close.Activated:Connect(function()handle:destroy()end))local mounted,mountReason=GuiHost.new(game,env,
parent):mount(gui)assert(mounted,mountReason)end)if not ok then handle:destroy();return nil,tostring(reason)end return handle end return BootReport end __modules["platform/Capabilities"
]=function()local Capabilities={}function Capabilities.detect(env,input)local result={touch=input.TouchEnabled,keyboard=input.KeyboardEnabled,mouse=input.MouseEnabled,api={},
inputMode="Unknown",executor="Không cung cấp tên",os="Không suy ra OS từ input"}for _,name in ipairs({"readfile","writefile","isfile","setclipboard","identifyexecutor","gethui"})
do result.api[name]=type(env[name])=="function"end if result.api.identifyexecutor then local ok,name,version=pcall(env.identifyexecutor)if ok then result.executor=tostring(name).." "
..tostring(version or"")end end result.inputMode=result.touch and(result.keyboard and"Touch + keyboard"or"Touch")or(result.keyboard and"Keyboard / mouse"or"Other")result.fileSave=
result.api.writefile result.fileLoad=result.api.readfile result.clipboard=result.api.setclipboard return result end return Capabilities end __modules["platform/ClientReady"]=
function()local ClientReady={}function ClientReady.await(dataModel,runtime,progress,timeout)for _,name in ipairs({"now","wait","defer","cancel"})do assert(type(runtime[name])=="function"
,"[BF-RUNTIME] Missing runtime API: "..name)end assert(dataModel,"[BF-CLIENT] Roblox game is unavailable; execute inside a Roblox client")local runService=dataModel:GetService("RunService"
)assert(runService:IsClient(),"[BF-CLIENT] A Roblox client is required (not a server Script)")local players=dataModel:GetService("Players")local deadline=runtime.now()+(timeout or
20)local lastStage local function waitFor(stage,reader)if lastStage~=stage then progress(stage);lastStage=stage end repeat local value=reader()if value then return value end
assert(runtime.now()<deadline,"[BF-TIMEOUT] Waited for "..stage.."; join the game fully and execute again")runtime.wait(math.min(0.1,deadline-runtime.now()))until false end
waitFor("game-loaded",function()return dataModel:IsLoaded()end)local player=waitFor("local-player",function()return players.LocalPlayer end)local playerGui=waitFor("player-gui",
function()return player:FindFirstChildOfClass("PlayerGui")end)return{player=player,playerGui=playerGui,runService=runService,runtime=runtime}end return ClientReady end __modules["platform/Diagnostics"
]=function()local Diagnostics={}function Diagnostics.report(app)local jobs={}for id,job in pairs(app.scheduler.jobs)do jobs[id]={state=job.state,enabled=job.enabled,stage=job.
stage,target=job.target,progress=job.progress,reason=job.reason}end local native=app.live local world=native and native.world local tools={}local containers={}if app.player.
Character then table.insert(containers,app.player.Character)end local backpack=app.player:FindFirstChildOfClass("Backpack")if backpack then table.insert(containers,backpack)end
for _,parent in ipairs(containers)do for _,child in ipairs(parent:GetChildren())do if child:IsA("Tool")then table.insert(tools,{name=child.Name,class=child.ClassName})end end end
return{schema=1,toolkit="0.5.5-source-backed-beta",placeId=game.PlaceId,placeVersion=game.PlaceVersion,connection=app.live and app.live.connection or app.connectionError,
runtimeQuestCount=#(app.adapter.catalog.quests or{}),bossQuestCount=#(app.adapter.catalog.bossQuests or{}),materialCount=#(app.adapter.catalog.materials or{}),raidObservation=
native and native.raidReport,eventObservation=native and native.eventReport,seaUnlockObservation=native and native.seaUnlockReport,combatObservation=native and native.combatReport
,npcSchema=native and native.npcSchema,questUIObservation=native and native.questUI and native.questUI.report,initialQuestRequest=native and native.initialQuest,questWidgetReport=
app.questDiagnostic,world=world and{ready=world.ready,enemyRoot=world.enemyRoot~=nil,remote=world.remote~=nil,enemies=#world.enemies,reason=world.reason},inputFallback=native and
native.attackInput and{available=native.attackInput.available,reason=native.attackInput.reason,managerAvailable=native.attackInput.managerAvailable,managerReason=native.
attackInput.managerReason,liveVerified=false},jobs=jobs,history=app.scheduler.history,raceProtocolReport=app.live and app.live.raceReport,universeId=game.GameId,capabilities=app.
capabilities,tools=tools,adapter=app.adapter.reason,gatewayUncertain=app.gateway.uncertain,budgetsReserved=table.clone(app.budget.reserved),testedOnThisExecutor=false,bootstrap=
app.env.BF_TOOLKIT_BOOT_LOG,guiHost={label=app.ui.host.label,attempts=app.ui.host.attempts,visibilityVerified=false},note="Chẩn đoán chỉ đọc; không xác nhận tính tương thích hay cơ chế Blox Fruits."
}end function Diagnostics.inspect(segments)assert(type(segments)=="table"and#segments>0 and#segments<=12,"Đường dẫn cần 1–12 thành phần")local object=game:GetService(segments[1])
for i=2,#segments do object=object:FindFirstChild(segments[i])assert(object,"Không tìm thấy thành phần đường dẫn: "..tostring(segments[i]))end local children={}for i,child in
ipairs(object:GetChildren())do if i>200 then break end local row={name=child.Name,class=child.ClassName}if child:IsA("ValueBase")then local ok,value=pcall(function()return child.
Value end)if ok and(type(value)=="string"or type(value)=="number"or type(value)=="boolean")then row.value=value end elseif child:IsA("BasePart")then row.position={child.Position.X
,child.Position.Y,child.Position.Z}end table.insert(children,row)end return{path=segments,class=object.ClassName,children=children,truncated=#object:GetChildren()>200}end return
Diagnostics end __modules["platform/Effects"]=function()local Scope=__require("core/Scope")local Effects={}Effects.__index=Effects function Effects.new(roots,runtime)return
setmetatable({roots=roots,runtime=runtime,originals={},scope=nil,generation=0},Effects)end function Effects:apply(instance)if instance:IsA("ParticleEmitter")or instance:IsA("Trail"
)or instance:IsA("Beam")or instance:IsA("PostEffect")then if self.originals[instance]==nil then self.originals[instance]=instance.Enabled end instance.Enabled=false end end
function Effects:set(enabled)self.generation+=1 if self.scope then self.scope:close();self.scope=nil end if not enabled then for instance,original in pairs(self.originals)do pcall(
function()if instance.Parent then instance.Enabled=original end end)end table.clear(self.originals)return end local generation=self.generation local scope=Scope.new()self.scope=
scope for _,root in ipairs(self.roots)do scope:connect(root.DescendantAdded,function(instance)if generation==self.generation then pcall(function()self:apply(instance)end)end end)
scope:connect(root.DescendantRemoving,function(instance)local original=self.originals[instance]if original~=nil then pcall(function()instance.Enabled=original end)end self.
originals[instance]=nil end)local thread=self.runtime.defer(function()for i,instance in ipairs(root:GetDescendants())do if generation~=self.generation then return end pcall(
function()self:apply(instance)end)if i%150==0 then self.runtime.wait()end end end)scope:add(function()pcall(self.runtime.cancel,thread)end)end end function Effects:destroy()self:
set(false)end return Effects end __modules["platform/Environment"]=function()local Environment={}local function fetch(getter)if type(getter)~="function"then return nil end local
ok,value=pcall(getter)return ok and type(value)=="table"and value or nil end local function read(container,key)if not container then return nil end local ok,value=pcall(function()
return container[key]end)if ok then return value end return nil end function Environment.resolve(getLocal,getShared,fallback)local shared,current=fetch(getShared),fetch(getLocal)
local backing=shared or current or fallback or{}local values,written={},{}return setmetatable({},{__index=function(_,key)if written[key]then return values[key]end local value=read(
shared,key)if value==nil then value=read(current,key)end if value==nil then value=read(fallback,key)end return value end,__newindex=function(_,key,value)written[key],values[key]=
true,value pcall(function()backing[key]=value end)end,})end return Environment end __modules["platform/GuiHost"]=function()local GuiHost={}GuiHost.__index=GuiHost function GuiHost
.new(dataModel,env,playerGui)return setmetatable({index=0,label="unmounted",attempts={},candidates={{label="gethui",get=function()assert(type(env.gethui)=="function","Optional gethui is unavailable"
)return env.gethui()end},{label="CoreGui",get=function()return dataModel:GetService("CoreGui")end},{label="PlayerGui",get=function()return playerGui end},}},GuiHost)end function
GuiHost:mount(gui,cycle)self.attempts={}local original=gui.Parent local start=cycle and self.index or 0 for step=1,#self.candidates do local index=((start+step-1)%#self.candidates
)+1 local candidate=self.candidates[index]local ok,reason=pcall(function()local parent=candidate.get()assert(parent and parent:IsA("Instance"),"UI parent is not an Instance")if
cycle and parent==original then return false end gui.Parent=parent assert(gui.Parent==parent,"UI parent assignment rejected")return true end)if ok and reason then self.index,self.
label=index,candidate.label table.insert(self.attempts,candidate.label..": parent assigned (visibility unverified)")return true,self.label end table.insert(self.attempts,candidate
.label..": "..(ok and"same parent"or tostring(reason)))if gui.Parent~=original then pcall(function()gui.Parent=original end)end end return false,table.concat(self.attempts," | ")
end return GuiHost end __modules["platform/Storage"]=function()local Storage={}Storage.__index=Storage local FILE="BloxFruitsToolkit-config-v1.json"function Storage.new(env,http,
config)return setmetatable({env=env,http=http,config=config},Storage)end function Storage:encode()return self.http:JSONEncode(self.config:export())end function Storage:decode(text
)if type(text)~="string"or#text>32768 then return false,"JSON quá lớn (tối đa 32 KiB)"end local ok,parsed=pcall(function()return self.http:JSONDecode(text)end)if not ok then
return false,"JSON không hợp lệ"end return self.config:import(parsed)end function Storage:save()if type(self.env.writefile)~="function"then return false,"Không hỗ trợ writefile; dùng Xuất JSON"
end local ok,err=pcall(function()self.env.writefile(FILE,self:encode())end)return ok,ok and"Đã lưu cấu hình (không lưu quyền chi tiêu/tác vụ bật)"or tostring(err)end function
Storage:load()if type(self.env.readfile)~="function"then return false,"Không hỗ trợ readfile; dùng Nhập JSON"end local ok,data=pcall(self.env.readfile,FILE)if not ok then return
false,"Không đọc được cấu hình: "..tostring(data)end return self:decode(data)end return Storage end __modules["quests/QuestSelector"]=function()local QuestSelector={}function
QuestSelector.choose(catalog,sea,level,position)local best,bestDistance=nil,math.huge for _,quest in ipairs(catalog or{})do if type(quest.id)=="string"and type(quest.minLevel)=="number"
and type(quest.maxLevel)=="number"and quest.sea==sea and level>=quest.minLevel and level<=quest.maxLevel and type(quest.evidence)=="string"and#quest.evidence>=8 then local
distance=math.huge local originType,destinationType=typeof(position),typeof(quest.position)if originType=="Vector3"and destinationType=="Vector3"then distance=(quest.position-
position).Magnitude end if not best or quest.minLevel>best.minLevel or(quest.minLevel==best.minLevel and(distance<bestDistance or(distance==bestDistance and quest.id<best.id)))
then best,bestDistance=quest,distance end end end return best end return QuestSelector end __modules["ui/Controls"]=function()local Theme=__require("ui/Theme")local Scope=
__require("core/Scope")local Controls={}Controls.__index=Controls Controls.colors=Theme.colors function Controls.make(class,props,parent)local object=Instance.new(class)local ok,
reason=pcall(function()for key,value in pairs(props or{})do object[key]=value end object.Parent=parent end)if not ok then object:Destroy();error("UI "..class..": "..tostring(
reason),2)end return object end function Controls.round(object,radius)Controls.make("UICorner",{CornerRadius=UDim.new(0,radius or 8)},object)end function Controls.new(parent,scope
,input,search,refresh)return setmetatable({parent=parent,scope=scope,input=input,search=string.lower(search or""),refresh=refresh,order=0,matches=0},Controls)end function Controls
:row(title,height)if self.search~=""and not string.find(string.lower(title),self.search,1,true)then return nil end self.order+=1 self.matches+=1 local row=Controls.make("Frame",{
Name="Control",BackgroundColor3=Controls.colors.card,BorderSizePixel=0,Size=UDim2.new(1,-4,0,height or 52),LayoutOrder=self.order},self.parent)Controls.round(row,5)Controls.make("UIStroke"
,{Color=Controls.colors.border,Thickness=1,Transparency=0.55},row)return row end function Controls:label(text,tone)local row=self:row(text,0)if not row then return end row.
BackgroundTransparency=1 local stroke=row:FindFirstChildOfClass("UIStroke");if stroke then stroke.Transparency=1 end row.AutomaticSize=Enum.AutomaticSize.Y Controls.make("UIPadding"
,{PaddingTop=UDim.new(0,10),PaddingBottom=UDim.new(0,10),PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)},row)return Controls.make("TextLabel",{BackgroundTransparency=1,
Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Text=text,TextWrapped=true,TextSize=12,Font=Enum.Font.Gotham,TextColor3=tone or Controls.colors.muted,TextXAlignment=
Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},row)end function Controls:button(text,action,danger)local row=self:row(text,48)if not row then return end Controls
.make("Frame",{Position=UDim2.fromOffset(0,12),Size=UDim2.new(0,2,1,-24),BackgroundColor3=danger and Controls.colors.red or Controls.colors.cyan,BorderSizePixel=0},row)local
button=Controls.make("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text=text,TextSize=12,Font=Enum.Font.GothamMedium,TextWrapped=true,TextXAlignment=Enum.
TextXAlignment.Left,TextColor3=danger and Controls.colors.red or Controls.colors.accent},row)Controls.make("UIPadding",{PaddingLeft=UDim.new(0,14),PaddingRight=UDim.new(0,30)},
button)Controls.make("TextLabel",{Position=UDim2.new(1,-26,0,0),Size=UDim2.new(0,22,1,0),BackgroundTransparency=1,Text=">",TextSize=16,Font=Enum.Font.Code,TextColor3=Controls.
colors.muted},row)self.scope:connect(button.Activated,action)end function Controls:toggle(title,getter,setter)local row=self:row(title,62)if not row then return end Controls.make("TextLabel"
,{BackgroundTransparency=1,Position=UDim2.fromOffset(12,0),Size=UDim2.new(1,-94,1,0),Text=title,TextWrapped=true,TextSize=13,Font=Enum.Font.GothamMedium,TextColor3=Controls.colors
.text,TextXAlignment=Enum.TextXAlignment.Left},row)local button=Controls.make("TextButton",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-8,0.5,0),Size=UDim2.fromOffset(68,
40),BorderSizePixel=0,TextSize=11,Font=Enum.Font.GothamBold},row)Controls.round(button,6)local knob=Controls.make("Frame",{Size=UDim2.fromOffset(5,22),Position=UDim2.fromOffset(7,
9),BackgroundColor3=Controls.colors.muted,BorderSizePixel=0},button)local function update()local value=getter()button.Text=value and"BẬT"or"TẮT"button.BackgroundColor3=value and
Controls.colors.accent or Controls.colors.raised button.TextColor3=value and Controls.colors.bg or Controls.colors.muted knob.Position=UDim2.fromOffset(value and 56 or 7,9)knob.
BackgroundColor3=value and Controls.colors.bg or Controls.colors.muted end update()table.insert(self.refresh,update)self.scope:connect(button.Activated,function()setter(not getter(
));update()end)end function Controls:dropdown(title,getter,options,setter)local row=self:row(title,78)if not row then return end Controls.make("TextLabel",{BackgroundTransparency=
1,Position=UDim2.fromOffset(12,5),Size=UDim2.new(1,-24,0,24),Text=title,TextSize=12,TextTruncate=Enum.TextTruncate.AtEnd,Font=Enum.Font.GothamMedium,TextColor3=Controls.colors.
text,TextXAlignment=Enum.TextXAlignment.Left},row)local selectButton=Controls.make("TextButton",{Position=UDim2.fromOffset(10,32),Size=UDim2.new(1,-20,0,38),BackgroundColor3=
Controls.colors.panel,BorderSizePixel=0,TextSize=13,Font=Enum.Font.Gotham,TextColor3=Controls.colors.accent,TextTruncate=Enum.TextTruncate.AtEnd},row)Controls.round(selectButton)
local choices=type(options)=="function"and options()or options local choiceScope=Scope.new()self.scope:add(function()choiceScope:close()end)local expanded=false local list=
Controls.make("ScrollingFrame",{Position=UDim2.fromOffset(10,76),Size=UDim2.new(1,-20,0,0),Visible=false,BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,CanvasSize
=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y},row)Controls.make("UIListLayout",{Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder},list)local function update()
local label=getter()for _,option in ipairs(choices)do local value=type(option)=="table"and option.value or option if value==getter()then label=type(option)=="table"and option.
label or option end end selectButton.Text=(#choices==0 and"Chưa có mục nào trong dữ liệu hiện tại"or(label==""and"Chọn…"or tostring(label))).."  ▾"end local function collapse()
expanded=false list.Visible=false row.Size=UDim2.new(1,-4,0,78)end local function rebuild()choiceScope:close()choiceScope=Scope.new()list:ClearAllChildren()Controls.make("UIListLayout"
,{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},list)choices=type(options)=="function"and options()or options for i,option in ipairs(choices)do local value=type(
option)=="table"and option.value or option local label=type(option)=="table"and option.label or option local choice=Controls.make("TextButton",{Size=UDim2.new(1,-4,0,44),Text=
tostring(label),TextSize=13,Font=Enum.Font.Gotham,TextColor3=Controls.colors.text,BackgroundColor3=Controls.colors.panel,BorderSizePixel=0,LayoutOrder=i},list)Controls.round(
choice,5)choiceScope:connect(choice.Activated,function()setter(value);update();collapse()end)end end self.scope:connect(selectButton.Activated,function()if expanded then collapse(
);return end rebuild();update()if#choices==0 then return end expanded=true local height=math.min(#choices*48,192)row.Size=UDim2.new(1,-4,0,82+height)list.Size,list.Visible=UDim2.
new(1,-20,0,height),true end)update()table.insert(self.refresh,update)end function Controls:liveLabel(title,getter,tone)local label=self:label(title,tone)if not label then return
end local function update()label.Text=getter()end update();table.insert(self.refresh,update)end function Controls:section(title,subtitle)local row=self:row(title.." "..(subtitle
or""),subtitle and 64 or 38)if not row then return end row.BackgroundTransparency=1 local stroke=row:FindFirstChildOfClass("UIStroke");if stroke then stroke.Transparency=1 end
Controls.make("Frame",{Position=UDim2.fromOffset(0,6),Size=UDim2.fromOffset(3,18),BackgroundColor3=Controls.colors.violet,BorderSizePixel=0},row)Controls.make("TextLabel",{
Position=UDim2.fromOffset(12,0),Size=UDim2.new(1,-14,0,30),BackgroundTransparency=1,Text=title,TextColor3=Controls.colors.text,TextSize=17,Font=Enum.Font.GothamBold,TextXAlignment
=Enum.TextXAlignment.Left},row)if subtitle then Controls.make("TextLabel",{Position=UDim2.fromOffset(2,32),Size=UDim2.new(1,-4,0,28),BackgroundTransparency=1,Text=subtitle,
TextColor3=Controls.colors.muted,TextSize=11,Font=Enum.Font.Gotham,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left},row)end end function Controls:metrics(title,items)
local row=self:row(title,82)if not row then return end row.BackgroundTransparency=1 local stroke=row:FindFirstChildOfClass("UIStroke");if stroke then stroke.Transparency=1 end for
i,item in ipairs(items)do local cell=Controls.make("Frame",{Position=UDim2.new((i-1)/#items,0,0,0),Size=UDim2.new(1/#items,-6,1,0),BackgroundColor3=Controls.colors.panel,
BorderSizePixel=0},row)Controls.round(cell,4)Controls.make("UIStroke",{Color=Controls.colors.border,Thickness=1},cell)Controls.make("Frame",{Size=UDim2.new(0.25,0,0,2),
BackgroundColor3=item.color or Controls.colors.cyan,BorderSizePixel=0},cell)Controls.make("TextLabel",{Position=UDim2.fromOffset(10,10),Size=UDim2.new(1,-20,0,20),Text=item.label,
BackgroundTransparency=1,TextColor3=Controls.colors.muted,TextSize=10,Font=Enum.Font.GothamMedium,TextXAlignment=Enum.TextXAlignment.Left},cell)local value=Controls.make("TextLabel"
,{Position=UDim2.fromOffset(10,34),Size=UDim2.new(1,-20,0,32),BackgroundTransparency=1,TextColor3=item.color or Controls.colors.cyan,TextSize=22,Font=Enum.Font.Code,TextXAlignment
=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},cell)local function update()value.Text=tostring(item.value())end update();table.insert(self.refresh,update)end end
function Controls:slider(title,getter,setter,minimum,maximum,step)local row=self:row(title,82)if not row then return end local label=Controls.make("TextLabel",{
BackgroundTransparency=1,Position=UDim2.fromOffset(12,4),Size=UDim2.new(1,-24,0,28),TextSize=13,Font=Enum.Font.GothamMedium,TextColor3=Controls.colors.text,TextXAlignment=Enum.
TextXAlignment.Left},row)local hit=Controls.make("TextButton",{Position=UDim2.fromOffset(18,32),Size=UDim2.new(1,-36,0,44),Text="",BackgroundTransparency=1,AutoButtonColor=false},
row)local track=Controls.make("Frame",{Size=UDim2.new(1,0,0,6),Position=UDim2.new(0,0,0.5,-3),BackgroundColor3=Controls.colors.panel,BorderSizePixel=0},hit)Controls.round(track,3)
local fill=Controls.make("Frame",{Size=UDim2.new(),BackgroundColor3=Controls.colors.accent,BorderSizePixel=0},track)Controls.round(fill,3)local thumb=Controls.make("Frame",{Size=
UDim2.fromOffset(20,20),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Controls.colors.accent,BorderSizePixel=0},track)Controls.round(thumb,10)local function update()local
value=getter()local ratio=math.clamp((value-minimum)/(maximum-minimum),0,1)label.Text=title.."  ·  "..string.format(step<1 and"%.1f"or"%.0f",value)fill.Size=UDim2.new(ratio,0,1,0)
thumb.Position=UDim2.fromScale(ratio,0.5)end local active,mouse=nil,false local pending local function move(position)local ratio=math.clamp((position.X-track.AbsolutePosition.X)/
math.max(1,track.AbsoluteSize.X),0,1)pending=math.clamp(minimum+math.floor(((maximum-minimum)*ratio)/step+0.5)*step,minimum,maximum)label.Text=title.."  ·  "..string.format(step<1
and"%.1f"or"%.0f",pending)fill.Size=UDim2.new(ratio,0,1,0)thumb.Position=UDim2.fromScale(ratio,0.5)end self.scope:connect(hit.InputBegan,function(input)if input.UserInputType==
Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then active,mouse=input,input.UserInputType==Enum.UserInputType.MouseButton1 move(input.Position)
end end)self.scope:connect(self.input.InputChanged,function(input)if active and(input==active or(mouse and input.UserInputType==Enum.UserInputType.MouseMovement))then move(input.
Position)end end)self.scope:connect(self.input.InputEnded,function(input)if active and(input==active or(mouse and input.UserInputType==Enum.UserInputType.MouseButton1))then active
=nil if pending~=nil then setter(pending);pending=nil end update()end end)update()table.insert(self.refresh,function()if not active then update()end end)end function Controls:
inputBox(title,text,callback,multiline)local row=self:row(title,multiline and 160 or 84)if not row then return nil end Controls.make("TextLabel",{Position=UDim2.fromOffset(10,4),
Size=UDim2.new(1,-20,0,24),Text=title,TextSize=13,Font=Enum.Font.Gotham,TextColor3=Controls.colors.text,TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1},row)local
box=Controls.make("TextBox",{Position=UDim2.fromOffset(10,32),Size=UDim2.new(1,-20,1,-40),Text=text or"",TextSize=12,Font=Enum.Font.Code,TextColor3=Controls.colors.text,
BackgroundColor3=Controls.colors.panel,BorderSizePixel=0,ClearTextOnFocus=false,MultiLine=multiline or false,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,
TextYAlignment=multiline and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center},row)Controls.round(box,6)if callback then self.scope:connect(box.FocusLost,function()callback(
box.Text)end)end return box end return Controls end __modules["ui/EvidencePage"]=function()local EvidencePage={}function EvidencePage.mount(app,ui)local pathText=""local function
show(title,value)local text=app.http:JSONEncode(value)ui:showText(title,#text<=65536 and text or string.sub(text,1,65536).."\n[Hiển thị giới hạn 64 KiB; clipboard/file giữ JSON đầy đủ]"
)if app.capabilities.clipboard then local ok,err=pcall(app.env.setclipboard,text)ui:notify(ok and"Đã sao chép đầy đủ JSON dữ liệu"or"Không copy được: "..tostring(err))end end
local function capture(label)local options={}if pathText~=""then local ok,path=pcall(function()return app.http:JSONDecode(pathText)end)if not ok or type(path)~="table"then ui:
notify("Đường dẫn phải là mảng JSON hợp lệ");return end options.path=path end local ok,reason=app:beginCapture(label,options)ui:notify(ok and"Đã xếp hàng chụp "..label.."; có thể hủy bằng Dừng tất cả"
or reason)end ui:addPage("capture","Dữ liệu",function(c)c:label("Dữ liệu • Chụp trước/sau một thao tác thủ công, chỉ đọc đối tượng. Không gọi remote, require module game hoặc chạy script từ GitHub."
)c:label("Dữ liệu • Để trống path sẽ dùng các đường dẫn có nguồn công khai và kiểm tra tồn tại. Đây là tham chiếu chưa kiểm thử trong game, không tự mở Auto Farm/V3.")c:inputBox("Dữ liệu • path JSON tùy chọn, ví dụ [\"LocalPlayer\",\"Data\"]"
,pathText,function(text)pathText=text end)c:button("Dữ liệu • chụp TRƯỚC thao tác",function()capture("before")end)c:button("Dữ liệu • chụp SAU thao tác",function()capture("after")
end)c:button("Dữ liệu • so sánh trước / sau",function()local ok,result=pcall(function()return app.evidence:compare("before","after")end)if ok then show("Chênh lệch quan sát",
result)else ui:notify(tostring(result))end end)c:button("Dữ liệu • xuất các snapshot",function()show("Snapshot chỉ đọc",app.evidence:export())end)c:button("Dữ liệu • lưu JSON snapshot vào filesystem executor"
,function()if not app.capabilities.fileSave then ui:notify("Không hỗ trợ writefile; dùng xuất JSON");return end local ok,err=pcall(function()app.env.writefile("BloxFruitsToolkit-evidence-v1.json"
,app.http:JSONEncode(app.evidence:export()))end)ui:notify(ok and"Đã lưu BloxFruitsToolkit-evidence-v1.json"or tostring(err))end)c:label("Dữ liệu • Tối đa 500 đối tượng/lần, giữ 6 snapshot. Tên trùng bị bỏ qua và báo rõ. TextBox, Source, cookie và tham số remote không được thu thập. Nội dung TextLabel chỉ đọc khi bạn chọn path."
)c:label("Dữ liệu • So sánh khác PlaceId/PlaceVersion hoặc khác phạm vi sẽ bị từ chối. Chênh lệch dữ liệu không tự chứng minh hoàn thành quest hay quy tắc race.")end)end return
EvidencePage end __modules["ui/Hud"]=function()local Controls=__require("ui/Controls")local Hud={}local make,colors=Controls.make,Controls.colors function Hud.corners(parent,color
,length)for _,corner in ipairs({{0,0},{1,0},{0,1},{1,1}})do local x,y=corner[1],corner[2]make("Frame",{AnchorPoint=Vector2.new(x,y),Position=UDim2.fromScale(x,y),Size=UDim2.
fromOffset(length or 18,2),BorderSizePixel=0,BackgroundColor3=color or colors.cyan},parent)make("Frame",{AnchorPoint=Vector2.new(x,y),Position=UDim2.fromScale(x,y),Size=UDim2.
fromOffset(2,length or 18),BorderSizePixel=0,BackgroundColor3=color or colors.cyan},parent)end end function Hud.header(parent)local grid=make("Frame",{Position=UDim2.new(0.44,0,0,
3),Size=UDim2.new(0.32,0,1,-6),BackgroundTransparency=1,ClipsDescendants=true},parent)for i=0,10 do make("Frame",{Position=UDim2.fromOffset(i*20,0),Size=UDim2.new(0,1,1,0),
BackgroundColor3=colors.border,BackgroundTransparency=0.7,BorderSizePixel=0},grid)end for i=1,3 do make("Frame",{Position=UDim2.fromOffset(0,i*14),Size=UDim2.new(1,0,0,1),
BackgroundColor3=colors.border,BackgroundTransparency=0.7,BorderSizePixel=0},grid)end make("Frame",{Position=UDim2.new(0,0,1,-1),Size=UDim2.new(1,0,0,1),BackgroundColor3=colors.
border,BorderSizePixel=0},parent)end return Hud end __modules["ui/Layout"]=function()local Layout={}function Layout.compute(viewWidth,viewHeight)local width=math.max(1,math.min(
920,viewWidth-16))local height=math.max(1,math.min(680,viewHeight-16))local short=height<430 local sidebar=width>=660 local header=short and 42 or 58 local rail=sidebar and(short
and 128 or 156)or 0 local tabsHeight=sidebar and 0 or(short and 36 or 42)local left=rail+12 local searchY=header+tabsHeight+8 local searchHeight=short and 32 or 38 local statusY=
searchY+searchHeight+8 local statusHeight=short and 48 or 74 local contentY=statusY+statusHeight+10 return{width=width,height=height,short=short,sidebar=sidebar,rail=rail,header=
header,tabsHeight=tabsHeight,left=left,searchY=searchY,searchHeight=searchHeight,statusY=statusY,statusHeight=statusHeight,contentY=contentY,contentWidth=math.max(1,width-left-12)
,contentHeight=math.max(1,height-contentY-30)}end return Layout end __modules["ui/Pages"]=function()local Diagnostics=__require("platform/Diagnostics")local Config=__require("core/Config"
)local EvidencePage=__require("ui/EvidencePage")local Theme=__require("ui/Theme")local LevelFarm=__require("features/LevelFarm")local InitialQuest=__require("features/InitialQuest"
)local QuestSelector=__require("quests/QuestSelector")local Pages={}function Pages.mount(app,ui)local function setting(c,key,title)c:toggle(title,function()return app.config:get(
key)end,function(value)app:setConfig(key,value)end)end local function slider(c,key,title,step)local spec=Config.schema[key]c:slider(title,function()return app.config:get(key)end,
function(value)app:setConfig(key,value)end,spec.min,spec.max,step or 1)end local function dropdown(c,key,title,options)c:dropdown(title,function()return app.config:get(key)end,
options or Config.schema[key].choices,function(value)app:setConfig(key,value)end)end local function catalog(c,key,title,name)dropdown(c,key,title,function()if app.live and app.
live.definition then app.live:refreshCatalog()end return app.adapter:options(name)end)end local function weaponOptions()local choices,seen={{value="",label="Tự chọn theo loại mastery"
}},{}local containers={app.player.Character,app.player:FindFirstChildOfClass("Backpack")}for _,parent in pairs(containers)do for _,tool in ipairs(parent:GetChildren())do if tool:
IsA("Tool")and not seen[tool.Name]then table.insert(choices,{value=tool.Name,label=tool.Name});seen[tool.Name]=true end end end return choices end local function feature(c,id,
title,start)local job=app.scheduler.jobs[id]local supported,missing=app.adapter:check(job.definition.requires or{})if not supported then c:label("CHƯA KẾT NỐI • "..title,Theme.
colors.amber)c:label(missing)return false end c:toggle(title,function()return app.scheduler.jobs[id].enabled end,function(enabled)if enabled then local ok,reason if start then ok,
reason=start()else ok,reason=app.scheduler:enable(id)end if not ok then ui:notify(reason)end else app.scheduler:disable(id)end end)c:liveLabel("Trạng thái "..title,function()
return(Theme.stateNames[job.state]or job.state).." • "..job.reason end)return true end local function export(title,data)local text=app.http:JSONEncode(data)ui:showText(title,text)
if app.capabilities.clipboard then local ok=pcall(app.env.setclipboard,text)ui:notify(ok and"Đã sao chép JSON"or"Clipboard bị từ chối; JSON hiện trên màn hình")end end app.
showQuestReport=function(report)ui:setHidden(false)export("Khung nhiệm vụ / dữ liệu GUI thực",report)end ui:addPage("Overview","Tổng quan",function(c)c:section("Bảng điều khiển","SESSION / Dữ liệu nhân vật & điều phối tác vụ"
)local function state()return app.live and app.live.world:snapshot()or{}end c:metrics("Sea level chủng tộc",{{label="SEA HIỆN TẠI",value=function()return state().sea or"—"end},{
label="CẤP ĐỘ",value=function()return state().level or"—"end},{label="RACE",value=function()return state().race or"—"end,color=Theme.colors.violet}})c:liveLabel("Tài nguyên HP Beli Fragments"
,function()local s=state()return"HP "..tostring(s.health or"?").."/"..tostring(s.maxHealth or"?").."    •    Beli "..tostring(s.beli or"?").."    •    Fragments "..tostring(s.
fragments or"?")end,Theme.colors.text)c:button("Kết nối game / làm mới dữ liệu nhiệm vụ",function()app.scheduler:stopAll("Làm mới kết nối")local ok,reason=app.scheduler:enable("connect"
)if not ok then ui:notify(reason)end end)c:liveLabel("Kết nối dữ liệu",function()return app.live and app.live.connection or(app.connectionError or app.adapter.reason)end)c:section("Bắt đầu nhanh"
)c:button("Mở Auto Farm",function()ui.selected="farm";ui.search.Text="";ui:render()end)c:button("Chọn vũ khí & mục tiêu PvE",function()ui.selected="combat";ui.search.Text="";ui:
render()end)c:label("Bản beta "..Theme.version.." • Menu cũ đã được bạn xác nhận trên Delta iOS. Các thao tác game mới cần kiểm thử trực tiếp.")c:label(app.capabilities.inputMode
.." • "..app.capabilities.executor)c:button("Chẩn đoán: xuất báo cáo chỉ đọc",function()export("Chẩn đoán",Diagnostics.report(app))end)c:button("Nhật ký tác vụ / lỗi gần nhất",
function()export("40 sự kiện gần nhất",app.scheduler.history)end)c:button("Làm mới danh sách Tool",function()ui:render();ui:notify("Đã đọc Tool của nhân vật")end)c:button("Dừng tất cả tác vụ"
,function()app.scheduler:stopAll();ui:notify("Đã dừng tất cả")end,true)end)EvidencePage.mount(app,ui)ui:addPage("farm","Farm",function(c)c:section("Auto Farm LV","Một chạm: đọc cấp thật, chọn vũ khí M1 và farm quest theo cấp hiện tại."
)c:button("AUTO FARM LV • bắt đầu theo cấp hiện tại",function()local _,reason=LevelFarm.start(app);ui:notify(reason)end)c:button("Nhận quest đầu tiên & Farm",function()local _,
reason=InitialQuest.start(app);ui:notify(reason)end)c:label("Dùng nút trên khi bạn chưa nhận quest và Farm báo thiếu khung Quest. Đến NPC, yêu cầu tối đa một lần trong phiên script; chỉ đánh sau khi đọc đúng quest. Không tự bỏ nhiệm vụ đang có."
)c:button("Kiểm tra khung nhiệm vụ",function()app.scheduler:stopAll("Dừng điều khiển để đọc báo cáo GUI")local ok,reason=app.scheduler:enable("questDiagnostic")ui:notify(ok and"Đang đọc GUI đầy đủ; báo cáo sẽ tự mở"
or reason)end)c:liveLabel("Auto Farm LV cấp và quest",function()local state=app.live and app.live.world:snapshot()or{}local selected=state.level and QuestSelector.choose(app.
adapter.catalog.quests,state.sea,state.level,state.position)return"LV "..tostring(state.level or"?").." • "..(selected and(selected.label.." / "..selected.id)or"Chờ dữ liệu quest"
)end)setting(c,"farm.unlockSeas","Theo chuỗi mở Sea khi đủ cấp (có bước thủ công)")c:button("Chạy riêng chuỗi nhiệm vụ mở Sea",function()local _,reason=LevelFarm.start(app,"seaUnlock"
);ui:notify(reason)end)c:label("Sea 2: Key → cửa → Ice Admiral → chuyển Sea. Sea 3: Bartilo → quyền gặp Don Swan → rip_indra → chuyển Sea. Puzzle Bartilo và nộp fruit cho Trevor cần làm thủ công. Sau teleport cần chạy lại loader."
)feature(c,"farm","Bật Auto Farm",function()if app.config:get("farm.quickStart")and app.live and app.live.definition then return LevelFarm.start(app)end return app.scheduler:
enable("farm")end)setting(c,"farm.quickStart","Tự chuẩn bị khi bật Farm • tắt để dùng cấu hình riêng")dropdown(c,"combat.weapon","Vũ khí dùng để farm",weaponOptions)dropdown(c,"travel.mode"
,"Di chuyển đến NPC / mục tiêu")dropdown(c,"farm.sea","Auto Farm • Sea")c:liveLabel("Catalog Auto Farm",function()return tostring(#(app.adapter.catalog.quests or{})).." nhiệm vụ có vị trí NPC trong phiên này."
end)c:label("Tự chờ dữ liệu tải và tiếp tục quest đang nhận nếu nhận diện được. Auto input thử Tool trước; nếu không giảm HP và có VirtualUser, menu thu nhỏ để thử input. Mở lại menu sẽ chặn input đó."
)c:button("Chẩn đoán Auto Farm",function()export("Auto Farm / dữ liệu và trạng thái",Diagnostics.report(app))end)c:label("Không tự bỏ nhiệm vụ đang có. Bộ đọc hiện nhận title có tên NPC và tiến độ x/y; giao diện quest khác cấu trúc/ngôn ngữ sẽ cần đối chiếu."
)end)ui:addPage("combat","Combat",function(c)c:section("Combat PvE","Trang bị • tiếp cận • kích hoạt Tool • kiểm tra HP.")feature(c,"combat","Combat PvE • tự đánh mục tiêu")local
tools={}local backpack=app.player:FindFirstChildOfClass("Backpack")local containers={}if app.player.Character then table.insert(containers,app.player.Character)end if backpack
then table.insert(containers,backpack)end local seen={}for _,parent in ipairs(containers)do for _,child in ipairs(parent:GetChildren())do if child:IsA("Tool")and not seen[child.
Name]then table.insert(tools,child.Name);seen[child.Name]=true end end end dropdown(c,"combat.weapon","Combat • vũ khí",weaponOptions)dropdown(c,"combat.input","Combat • cách kích hoạt đòn đánh"
)dropdown(c,"combat.enemy","Combat • loại NPC muốn đánh",function()local choices,seen={{value="",label="NPC gần nhất"}},{}if app.live then app.live.world:refresh(true)for _,enemy
in ipairs(app.live.world.enemies)do if not seen[enemy.name]then table.insert(choices,{value=enemy.name,label=enemy.name});seen[enemy.name]=true end end end return choices end)c:
button("Combat • trang bị Tool đã chọn",function()if app.scheduler.active then ui:notify("Hãy dừng tác vụ trước khi trang bị thủ công");return end local ok,reason=app.combat:equip(
app.config:get("combat.weapon"))ui:notify(ok and"Đã xác nhận Tool được trang bị"or reason)end)dropdown(c,"combat.mastery","Combat • loại mastery")setting(c,"combat.trainMastery","Đổi vũ khí để luyện mastery"
)slider(c,"combat.finishAt","Combat • đổi sang vũ khí mastery khi HP %")slider(c,"combat.interval","Combat • khoảng cách đòn đánh (giây)",0.1)slider(c,"combat.range","Combat • khoảng cách tiếp cận (stud)"
)if app.adapter:check({"combat.skills","combat.cast"})then setting(c,"combat.skills","Combat • kỹ năng theo cooldown")c:inputBox("Combat • phím kỹ năng",app.config:get("combat.skillKeys"
),function(text)app:setConfig("combat.skillKeys",text)end)else c:label("Kỹ năng Z/X/C: chưa có bộ đọc unlock/cooldown đã xác minh. Không tự gửi phím mù.",Theme.colors.amber)end c:
label("Auto: thử Tool → VirtualUser → VirtualInputManager nếu có API. Input chuột cần thu nhỏ menu và đóng ô nhập liệu; chưa xác minh trên Delta. Mỗi chế độ dừng sau tối đa 5 lần không giảm HP. Skill vẫn cần dữ liệu cooldown."
)end)ui:addPage("boss","Boss",function(c)c:section("Theo dõi Boss","NPC có nhãn Boss và nhiệm vụ một mục tiêu từ dữ liệu game.")feature(c,"boss","Boss • theo dõi spawn và chiến đấu"
)catalog(c,"boss.target","Boss • mục tiêu","boss")setting(c,"boss.quest","Boss • nhận quest phù hợp cấp khi có")dropdown(c,"combat.weapon","Boss • vũ khí",weaponOptions)c:label("Bật nhận quest: tới NPC, xác nhận title, săn mục tiêu và chỉ nhận lượt mới khi đã đối chiếu thưởng. Boss đặc biệt chưa có quest/điều kiện summon được hỗ trợ thì hãy tắt tùy chọn này."
)end)ui:addPage("materials","Materials",function(c)c:section("Materials & Inventory","Chọn nguồn NPC theo Sea; hoàn tất theo số lượng inventory.")feature(c,"materials","Materials • farm đến số lượng mục tiêu"
)catalog(c,"materials.target","Materials • nguyên liệu trong Sea này","materials")slider(c,"materials.count","Materials • tổng số muốn có")slider(c,"materials.noDropTimeout","Materials • dừng nếu không tăng số lượng (giây)"
)dropdown(c,"combat.weapon","Materials • vũ khí",weaponOptions)c:liveLabel("Materials số lượng hiện tại",function()local inventory=app.live and app.live.inventorySnapshot local
selected=app.config:get("materials.target")if not inventory or selected==""then return"Bật tác vụ hoặc đọc inventory để xem số lượng."end local total=0 for _,item in pairs(
inventory)do if item.Name==selected then if type(item.Count)~="number"then return"Inventory không cung cấp Count cho "..selected end total+=item.Count end end return selected.." • lần đọc gần nhất: "
..total.."/"..app.config:get("materials.count")end)c:label("Nguồn NPC được đối chiếu từ mã công khai; có thể đã thay đổi. Chỉ đi tới spawn đọc được trong phiên này. Không coi số quái đã hạ là số nguyên liệu đã nhận."
)c:button("Đọc inventory từ máy chủ",function()local ok,reason=app.scheduler:enable("inventory");if not ok then ui:notify(reason)end end)local inventory=app.live and app.live.
inventorySnapshot if inventory then local shown=0 for _,item in pairs(inventory)do if type(item)=="table"and type(item.Name)=="string"and shown<60 then shown+=1 c:label(item.Name
.." • "..tostring(item.Count or"không trả Count"))end end end end)ui:addPage("race","Race",function(c)c:section("Race V3","Đọc race và phản hồi NPC, phân biệt rõ bước cần người chơi."
)feature(c,"race",app.env.BF_TOOLKIT_ADAPTER and"Race • tự động theo adapter riêng"or"Race • kiểm tra trạng thái V2/V3")dropdown(c,"race.version","Race • phiên bản đích")c:label("Chưa có Auto V3 hoàn chỉnh: mới đọc được mã trạng thái NPC. Chưa tự nhận nhiệm vụ, tự mua nâng cấp hoặc nhận hoàn thành. V4 chưa thể tự động hóa từ dữ liệu hiện có."
,Theme.colors.amber)c:button("Xuất báo cáo Race để đối chiếu",function()export("Race — dữ liệu nhận từ game",app.live and app.live.raceReport or{status="Bật kiểm tra Race trước"})
end)end)ui:addPage("raid","Raid",function(c)c:section("Raid đang tham gia","Đọc timer, theo đảo hiện có và đánh NPC trong phạm vi.")if not feature(c,"raid","Raid • hỗ trợ di chuyển / PvE"
)then return end catalog(c,"raid.target","Raid • phiên hỗ trợ","raid")slider(c,"raid.range","Raid • phạm vi NPC quanh đảo (stud)")dropdown(c,"combat.weapon","Raid • vũ khí",
weaponOptions)if app.adapter:check({"raid.awakening","raid.awaken"})then setting(c,"raid.awaken","Raid • awakening khi đủ điều kiện và ngân sách")else c:label("Bạn chọn loại raid, mua chip và bắt đầu trong game. Awakening chưa có bộ đọc báo giá/điều kiện. Timer biến mất không được coi là thắng raid."
,Theme.colors.amber)end end)ui:addPage("events","Sea Events",function(c)c:section("Sea Events","Hỗ trợ PvE khi NPC biển đã xuất hiện gần bạn ở Sea 3.")if not feature(c,"events","Sea Events • đánh NPC đã chọn"
)then return end catalog(c,"events.target","Sea Events • mục tiêu","events")slider(c,"events.range","Sea Events • phạm vi tìm NPC (stud)")dropdown(c,"combat.weapon","Sea Events • vũ khí"
,weaponOptions)c:label("Hỗ trợ Terrorshark, Shark, Piranha, Fish Crew Member trong Enemies. Bạn cần tới vùng sự kiện trước. Chưa có tự lái thuyền, Leviathan, Kitsune hoặc Sea Beast."
)end)ui:addPage("fruit","Fruit",function(c)c:section("Fruit Radar","Quét Tool fruit trong thế giới và hành trang, thông báo khi phát hiện.")feature(c,"fruit","Fruit • theo dõi và thông báo phát hiện"
)setting(c,"fruit.pickup","Fruit • cho phép nhặt khi có thể")setting(c,"fruit.store","Fruit • cho phép cất khi có thể")c:label("Nhặt bằng tiếp cận Handle; chỉ nhận đã nhặt khi Tool vào hành trang. Cất cần OriginalName và Count trong inventory; thiếu dữ liệu sẽ dừng."
)end)ui:addPage("stats","Stats",function(c)c:section("Phân bổ Stats","Theo tỷ lệ, xác nhận từng chỉ số và tuân thủ ngân sách điểm.")c:inputBox("Stats • cap chỉ số đang hiển thị trong game"
,tostring(app.config:get("stats.cap")),function(text)app:setConfig("stats.cap",tonumber(text))end)feature(c,"stats","Stats • tự phân bổ điểm theo tỷ lệ")for _,key in ipairs({"melee"
,"defense","sword","gun","fruit"})do slider(c,"stats."..key,"Stats • tỷ lệ "..key)end slider(c,"stats.batch","Stats • tối đa điểm mỗi lượt")c:label("Stats: số lượng là tỷ lệ trọng số. Phải bật quyền stats và budget.Points. Chỉ xác nhận hoàn tất khi từng stat đã tăng đúng số điểm."
)end)ui:addPage("travel","Travel",function(c)c:section("Travel","Địa điểm và NPC được đọc từ phiên chơi hiện tại.")dropdown(c,"travel.mode","Travel • kiểu di chuyển")slider(c,"travel.speed"
,"Travel • tốc độ Tween (stud/giây)")feature(c,"travel","Travel • đi tới đảo / NPC / địa điểm")catalog(c,"travel.target","Travel • địa điểm có Sea trong tên","travel")slider(c,"travel.timeout"
,"Travel • thời gian đi bộ tối đa (giây)")c:label("Đi bộ dùng đường đi của game; Tween dịch chuyển từng đoạn và kiểm tra vị trí thực. Server có thể chỉnh lại vị trí. Chuyển Sea vẫn cần mở khóa theo luật game; không tự reinject."
)end)local importText,inspectPath="",""ui:addPage("Settings","Settings",function(c)c:section("Cài đặt","Lưu cấu hình, giảm hiệu ứng và giới hạn tài nguyên.")setting(c,"settings.lowEffects"
,"Settings • giảm particle / trail / beam / post-effect")dropdown(c,"settings.hotkey","Settings • phím ẩn/hiện trên PC")c:label("Quyền chi tiêu mặc định tắt; không lưu quyền này vào JSON. Ngân sách tính tổng đã giữ chỗ trong phiên, không tự hoàn lại khi mất phản hồi."
)for _,key in ipairs({"purchase","awakening","race","stats"})do setting(c,"spend."..key,"Settings • cho phép chi tiêu "..key)end for _,key in ipairs({"Beli","Fragments","Points"})
do c:inputBox("Settings • ngân sách phiên "..key,tostring(app.config:get("budget."..key)),function(text)app:setConfig("budget."..key,tonumber(text))end)end c:button("Settings • lưu cấu hình"
,function()local _,reason=app.storage:save();ui:notify(reason)end)c:button("Settings • khôi phục cấu hình",function()app.scheduler:stopAll("Nạp cấu hình")local ok,reason=app.
storage:load();ui:notify(ok and"Đã khôi phục cấu hình; tác vụ vẫn tắt"or reason);ui:render()end)c:button("Settings • xuất JSON cấu hình",function()export("Cấu hình",app.config:
export())end)c:inputBox("Settings • dán JSON cấu hình",importText,function(text)importText=text end,true)c:button("Settings • nhập JSON đã dán",function()app.scheduler:stopAll("Nhập cấu hình"
)local ok,reason=app.storage:decode(importText);ui:notify(ok and"Đã nhập cấu hình"or reason);ui:render()end)c:inputBox("Diagnostics • đường dẫn JSON, ví dụ [\"Workspace\"]",
inspectPath,function(text)inspectPath=text end)c:button("Diagnostics • đọc tối đa 200 con của đường dẫn",function()local ok,result=pcall(function()return Diagnostics.inspect(app.
http:JSONDecode(inspectPath))end)if ok then export("Đối tượng chỉ đọc",result)else ui:notify(tostring(result))end end)c:button("Settings • báo cáo API / budget / phiên bản",
function()export("Chẩn đoán",Diagnostics.report(app))end)c:button("Settings • đóng và giải phóng toàn bộ menu",function()app:destroy()end,true)end)ui:render()end return Pages end
__modules["ui/Theme"]=function()local Theme={}Theme.colors={bg=Color3.fromRGB(7,12,18),panel=Color3.fromRGB(11,20,29),card=Color3.fromRGB(15,25,35),raised=Color3.fromRGB(20,42,53)
,border=Color3.fromRGB(37,67,80),text=Color3.fromRGB(225,243,248),muted=Color3.fromRGB(142,169,184),accent=Color3.fromRGB(65,232,235),cyan=Color3.fromRGB(65,232,235),violet=Color3
.fromRGB(166,131,255),green=Color3.fromRGB(74,224,166),amber=Color3.fromRGB(255,197,102),red=Color3.fromRGB(255,104,133),}Theme.version="0.5.5"Theme.brand="ALL CHEAT"Theme.
stateNames={idle="Sẵn sàng",starting="Đang bắt đầu",running="Đang chạy",waiting="Đang chờ",completed="Hoàn thành lượt",error="Cần xử lý",cancelled="Đã dừng"}Theme.icons={Overview="AC"
,evidence="DB",farm="AF",combat="PVE",boss="BS",materials="MT",race="V3",raid="RD",events="SEA",fruit="FR",stats="ST",travel="GO",Settings="CFG"}return Theme end __modules["ui/Window"
]=function()local Scope=__require("core/Scope")local Controls=__require("ui/Controls")local Theme=__require("ui/Theme")local Layout=__require("ui/Layout")local Hud=__require("ui/Hud"
)local GuiHost=__require("platform/GuiHost")local Window={}Window.__index=Window local make,colors=Controls.make,Controls.colors local function label(parent,text,size,bold)return
make("TextLabel",{Text=text,TextSize=size,BackgroundTransparency=1,TextColor3=colors.text,Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment
.Left,TextTruncate=Enum.TextTruncate.AtEnd},parent)end function Window.new(app)local self=setmetatable({app=app,scope=Scope.new(),refresh={},pages={},selected="Overview",lastToast
="Chọn một tác vụ để bắt đầu • không tự chi tài nguyên",hidden=false},Window)app.ui=self self.gui=make("ScreenGui",{Name="ALL_CHEAT_BF",ResetOnSpawn=false,ZIndexBehavior=Enum.
ZIndexBehavior.Sibling,DisplayOrder=100000,IgnoreGuiInset=false,Enabled=true},nil)self.host=GuiHost.new(game,app.env,app.playerGui)pcall(function()self.gui.ScreenInsets=Enum.
ScreenInsets.DeviceSafeInsets end)self.screen=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1},self.gui)self.panel=make("Frame",{Name="Window",Position=UDim2.
fromOffset(8,8),Size=UDim2.fromOffset(640,590),BackgroundColor3=colors.bg,BorderSizePixel=0,ClipsDescendants=true,Active=true},self.screen)Controls.round(self.panel,6)make("UIStroke"
,{Color=colors.border,Thickness=1},self.panel)make("Frame",{Size=UDim2.new(0.55,0,0,2),BackgroundColor3=colors.accent,BorderSizePixel=0},self.panel)make("Frame",{Position=UDim2.
fromScale(0.55,0),Size=UDim2.new(0.45,0,0,2),BackgroundColor3=colors.violet,BorderSizePixel=0},self.panel)self.header=make("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,
58)},self.panel)Hud.header(self.header)self.logo=make("TextLabel",{Position=UDim2.fromOffset(12,11),Size=UDim2.fromOffset(34,34),Text="AC",TextColor3=colors.cyan,TextSize=16,Font=
Enum.Font.Code,BackgroundColor3=colors.raised,BorderSizePixel=0},self.header)Hud.corners(self.logo,colors.cyan,8)self.brand=label(self.header,Theme.brand,16,true)self.brand.
Position,self.brand.Size=UDim2.fromOffset(56,8),UDim2.new(1,-210,0,24)self.subtitle=label(self.header,"HUD  //  "..Theme.version.." BETA",9,false)self.subtitle.Font=Enum.Font.Code
self.subtitle.TextColor3=colors.muted self.subtitle.Position,self.subtitle.Size=UDim2.fromOffset(57,32),UDim2.new(1,-210,0,16)self.stop=make("TextButton",{Position=UDim2.new(1,-
132,0,10),Size=UDim2.fromOffset(82,38),Text="DỪNG",BackgroundColor3=colors.raised,TextColor3=colors.red,Font=Enum.Font.GothamBold,TextSize=12,BorderSizePixel=0},self.header)
Controls.round(self.stop,5)make("UIStroke",{Color=colors.red,Thickness=1,Transparency=0.5},self.stop)self.minimize=make("TextButton",{Position=UDim2.new(1,-44,0,10),Size=UDim2.
fromOffset(36,38),Text="−",BackgroundTransparency=1,TextColor3=colors.muted,Font=Enum.Font.Gotham,TextSize=24},self.header)self.sidebarBg=make("Frame",{BackgroundColor3=colors.
panel,BorderSizePixel=0},self.panel)self.tabs=make("ScrollingFrame",{BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,ScrollBarImageColor3=colors.accent,CanvasSize=
UDim2.new()},self.panel)self.tabLayout=make("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},self.tabs)self.search=make("TextBox",{Text="",
PlaceholderText="Tìm chức năng…",ClearTextOnFocus=false,TextSize=12,Font=Enum.Font.Gotham,TextColor3=colors.text,PlaceholderColor3=colors.muted,BackgroundColor3=colors.panel,
BorderSizePixel=0,TextXAlignment=Enum.TextXAlignment.Left},self.panel)Controls.round(self.search,4)make("UIStroke",{Color=colors.border,Thickness=1},self.search)make("UIPadding",{
PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)},self.search)self.statusCard=make("Frame",{BackgroundColor3=colors.panel,BorderSizePixel=0,ClipsDescendants=true},self.panel
)Controls.round(self.statusCard,4)make("UIStroke",{Color=colors.border,Thickness=1},self.statusCard)Hud.corners(self.statusCard,colors.cyan,8)self.statusDot=make("Frame",{Position
=UDim2.fromOffset(10,12),Size=UDim2.fromOffset(5,5),BackgroundColor3=colors.cyan,BorderSizePixel=0},self.statusCard)Controls.round(self.statusDot,3)self.stateTitle=label(self.
statusCard,"SẴN SÀNG",10,true)self.stateTitle.Position,self.stateTitle.Size=UDim2.fromOffset(22,6),UDim2.new(1,-95,0,18)self.stateTitle.Font=Enum.Font.Code local detailHint=label(
self.statusCard,"CHI TIẾT +",9,true)detailHint.Position,detailHint.Size=UDim2.new(1,-73,0,6),UDim2.fromOffset(67,18)detailHint.TextColor3=colors.muted self.stateTitle.TextColor3=
colors.cyan self.status=label(self.statusCard,"",11,false)self.status.Position,self.status.Size=UDim2.fromOffset(10,27),UDim2.new(1,-20,1,-32)self.status.TextColor3,self.status.
TextWrapped=colors.muted,true self.status.TextYAlignment,self.status.TextTruncate=Enum.TextYAlignment.Top,Enum.TextTruncate.None self.progress=make("Frame",{Position=UDim2.new(0,0
,1,-3),Size=UDim2.new(0,0,0,3),BackgroundColor3=colors.cyan,BorderSizePixel=0},self.statusCard)local details=make("TextButton",{Size=UDim2.fromScale(1,1),Text="",
BackgroundTransparency=1},self.statusCard)self.scope:connect(details.Activated,function()self:showText("Trạng thái tác vụ",self.fullStatus or self.status.Text)end)self.content=
make("ScrollingFrame",{BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=colors.accent,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.
AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y},self.panel)self.footer=label(self.panel,"",10,false)self.footer.TextColor3=colors.muted self.floating=make("TextButton"
,{Position=UDim2.fromOffset(12,100),Size=UDim2.fromOffset(54,54),Text="AC",TextSize=18,Font=Enum.Font.Code,TextColor3=colors.cyan,BackgroundColor3=colors.bg,BorderSizePixel=0,
Visible=false},self.screen)Controls.round(self.floating,8)self.floatingStroke=make("UIStroke",{Color=colors.cyan,Thickness=2},self.floating)self.scope:connect(self.stop.Activated,
function()app.scheduler:stopAll();self:notify("Đã dừng tất cả tác vụ")end)self.scope:connect(self.minimize.Activated,function()self:setHidden(true)end)self.scope:connect(self.
floating.Activated,function()if not self.draggedFloat then self:setHidden(false)end end)self:drag(self.header,self.panel,false)self:drag(self.floating,self.floating,true)self.
scope:connect(app.input.InputBegan,function(input,processed)if processed or app.input:GetFocusedTextBox()then return end if app.input.KeyboardEnabled and input.KeyCode==Enum.
KeyCode[app.config:get("settings.hotkey")]then self:setHidden(not self.hidden)end end)self.scope:connect(self.screen:GetPropertyChangedSignal("AbsoluteSize"),function()self:resize(
)end)self.scope:connect(self.search:GetPropertyChangedSignal("Text"),function()self:render()end)local mounted,reason=self.host:mount(self.gui)assert(mounted,"[BF-GUI] "..reason)
self:resize()return self end function Window:resize()local l=Layout.compute(self.screen.AbsoluteSize.X,self.screen.AbsoluteSize.Y)self.layout=l self.panel.Size=UDim2.fromOffset(l.
width,l.height)self.header.Size=UDim2.new(1,0,0,l.header)self.logo.Position,self.logo.Size=UDim2.fromOffset(12,l.short and 6 or 11),UDim2.fromOffset(l.short and 30 or 34,l.short
and 30 or 34)self.brand.Position=UDim2.fromOffset(56,l.short and 8 or 8)self.subtitle.Visible=not l.short self.stop.Position,self.stop.Size=UDim2.new(1,-132,0,l.short and 3 or 10)
,UDim2.fromOffset(82,l.short and 36 or 38)self.minimize.Position=UDim2.new(1,-44,0,l.short and 2 or 10)self.sidebarBg.Visible=l.sidebar self.sidebarBg.Position,self.sidebarBg.Size
=UDim2.fromOffset(0,l.header),UDim2.new(0,l.rail,1,-l.header)self.tabs.Position=UDim2.fromOffset(8,l.header+4)self.tabs.Size=l.sidebar and UDim2.new(0,l.rail-16,1,-l.header-16)or
UDim2.new(1,-16,0,l.short and 34 or 38)self.tabs.ScrollingDirection=l.sidebar and Enum.ScrollingDirection.Y or Enum.ScrollingDirection.X self.tabs.AutomaticCanvasSize=l.sidebar
and Enum.AutomaticSize.Y or Enum.AutomaticSize.X self.tabLayout.FillDirection=l.sidebar and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal for _,page in ipairs(self.
pages)do page.button.Size=l.sidebar and UDim2.new(1,-3,0,38)or UDim2.fromOffset(math.max(76,#page.title*6+18),l.short and 34 or 36)page.button.TextXAlignment=l.sidebar and Enum.
TextXAlignment.Left or Enum.TextXAlignment.Center page.button.Text=l.sidebar and("  "..(Theme.icons[page.id]or"DB").."   "..page.title)or page.title end self.search.Position,self.
search.Size=UDim2.fromOffset(l.left,l.searchY),UDim2.fromOffset(l.contentWidth,l.searchHeight)self.statusCard.Position,self.statusCard.Size=UDim2.fromOffset(l.left,l.statusY),
UDim2.fromOffset(l.contentWidth,l.statusHeight)self.content.Position,self.content.Size=UDim2.fromOffset(l.left,l.contentY),UDim2.fromOffset(l.contentWidth,l.contentHeight)self.
footer.Position,self.footer.Size=UDim2.fromOffset(l.left,l.height-25),UDim2.fromOffset(l.contentWidth,20)self:clamp(self.panel);self:clamp(self.floating)end function Window:
recover(cycle)local ok,reason=true,self.host.label if cycle or not self.gui.Parent then ok,reason=self.host:mount(self.gui,cycle)end self.gui.Enabled=true;self:setHidden(false)
self.panel.Position=UDim2.fromOffset(8,8);self:clamp(self.panel)return ok,reason end function Window:clamp(object)local area,size=self.screen.AbsoluteSize,object.AbsoluteSize
object.Position=UDim2.fromOffset(math.clamp(object.Position.X.Offset,0,math.max(0,area.X-size.X)),math.clamp(object.Position.Y.Offset,0,math.max(0,area.Y-size.Y)))end function
Window:drag(handle,target,floating)local active,mouse,start,origin self.scope:connect(handle.InputBegan,function(input)if input.UserInputType==Enum.UserInputType.Touch or input.
UserInputType==Enum.UserInputType.MouseButton1 then active,mouse,start,origin=input,input.UserInputType==Enum.UserInputType.MouseButton1,input.Position,target.Position if floating
then self.draggedFloat=false end end end)self.scope:connect(self.app.input.InputChanged,function(input)if active and(input==active or(mouse and input.UserInputType==Enum.
UserInputType.MouseMovement))then local delta=input.Position-start if floating and delta.Magnitude>6 then self.draggedFloat=true end target.Position=UDim2.fromOffset(origin.X.
Offset+delta.X,origin.Y.Offset+delta.Y);self:clamp(target)end end)self.scope:connect(self.app.input.InputEnded,function(input)if input==active or(mouse and input.UserInputType==
Enum.UserInputType.MouseButton1)then active,mouse=nil,false end end)end function Window:setHidden(value)self.hidden=value self.panel.Visible,self.floating.Visible=not value,value
end function Window:notify(message)self.lastToast=tostring(message);self.footer.Text=self.lastToast end function Window:addPage(id,title,render)local page={id=id,title=title,
render=render}table.insert(self.pages,page)page.button=make("TextButton",{Size=UDim2.fromOffset(80,38),Text=title,BackgroundColor3=colors.panel,TextColor3=colors.muted,
BorderSizePixel=0,TextSize=11,Font=Enum.Font.GothamMedium,LayoutOrder=#self.pages},self.tabs)Controls.round(page.button,4)page.marker=make("Frame",{Size=UDim2.new(0,2,1,-12),
Position=UDim2.fromOffset(0,6),BackgroundColor3=colors.cyan,BorderSizePixel=0,Visible=false},page.button)self.scope:connect(page.button.Activated,function()self.selected=id if
self.search.Text~=""then self.search.Text=""else self:render()end end)self:resize()end function Window:render()if self.pageScope then self.pageScope:close()end self.pageScope,self
.refresh=Scope.new(),{}self.content:ClearAllChildren()make("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder},self.content)make("UIPadding",{PaddingTop=
UDim.new(0,2),PaddingBottom=UDim.new(0,8)},self.content)local controls=Controls.new(self.content,self.pageScope,self.app.input,self.search.Text,self.refresh)for _,page in ipairs(
self.pages)do local selected=page.id==self.selected page.button.BackgroundColor3=selected and colors.raised or colors.panel page.button.TextColor3=selected and colors.accent or
colors.muted page.marker.Visible=selected if self.search.Text~=""or selected then page.render(controls)end end if controls.matches==0 then controls.search="";controls:label("Không tìm thấy chức năng phù hợp."
)end self.content.CanvasPosition=Vector2.zero end function Window:update()for _,fn in ipairs(self.refresh)do pcall(fn)end local active=self.app.scheduler.active local job=active
and active.job or self.app.scheduler.jobs[self.selected]if not job and self.app.scheduler.lastIssue then job=self.app.scheduler.jobs[self.app.scheduler.lastIssue]end if not job
then for _,id in ipairs(self.app.scheduler.order)do if self.app.scheduler.jobs[id].enabled then job=self.app.scheduler.jobs[id];break end end end local fraction=0 if job then self
.stateTitle.Text=string.upper(Theme.stateNames[job.state]or job.state).."  /  "..job.id self.fullStatus=job.stage.." • "..job.target.." • "..job.progress.."\n"..job.reason self.
status.Text=self.fullStatus self.statusDot.BackgroundColor3=job.state=="error"and colors.red or(job.state=="waiting"and colors.amber or colors.cyan)local current,total=job.
progress:match("(%d+)%s*/%s*(%d+)")if current and tonumber(total)>0 then fraction=math.clamp(tonumber(current)/tonumber(total),0,1)end else self.stateTitle.Text="PHIÊN CHƠI  /  "
..self.app.capabilities.inputMode local world=self.app.live and self.app.live.world local s=world and world:snapshot()or{}self.status.Text=s.sea and("Sea "..s.sea.."  •  Level "..
tostring(s.level or"?").."  •  "..tostring(s.race or"Chưa rõ race").."\n"..(self.app.live.connection or world.reason))or(self.app.connectionError or self.app.adapter.reason)self.
fullStatus=self.status.Text self.statusDot.BackgroundColor3=colors.cyan end self.progress.Size=UDim2.new(fraction,0,0,3)self.stateTitle.TextColor3=self.statusDot.BackgroundColor3
self.floatingStroke.Color=self.statusDot.BackgroundColor3 self.footer.Text=self.lastToast end function Window:showText(title,text)if self.modalScope then self.modalScope:close()
end if self.modal then self.modal:Destroy()end self.modalScope=Scope.new()local modal=make("Frame",{Position=UDim2.fromScale(0.04,0.08),Size=UDim2.fromScale(0.92,0.84),
BackgroundColor3=colors.panel,BorderSizePixel=0,ZIndex=20,Active=true},self.screen)self.modal=modal;Controls.round(modal,14)local heading=label(modal,title,14,true)heading.
Position,heading.Size,heading.ZIndex=UDim2.fromOffset(14,8),UDim2.new(1,-70,0,32),21 local scroll=make("ScrollingFrame",{Position=UDim2.fromOffset(12,48),Size=UDim2.new(1,-24,1,-
60),BackgroundColor3=colors.bg,BorderSizePixel=0,ScrollBarThickness=4,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ZIndex=21},modal)make("TextBox",{Position=
UDim2.fromOffset(8,8),Size=UDim2.new(1,-20,0,100),Text=tostring(text),AutomaticSize=Enum.AutomaticSize.Y,MultiLine=true,ClearTextOnFocus=false,TextWrapped=true,TextEditable=false,
TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,BackgroundTransparency=1,TextColor3=colors.text,Font=Enum.Font.Code,TextSize=12,ZIndex=21},scroll)
local close=make("TextButton",{Position=UDim2.new(1,-48,0,4),Size=UDim2.fromOffset(44,40),Text="×",TextSize=24,Font=Enum.Font.Gotham,BackgroundTransparency=1,TextColor3=colors.red
,ZIndex=21},modal)self.modalScope:connect(close.Activated,function()self.modalScope:close();modal:Destroy()if self.modal==modal then self.modal=nil end end)end function Window:
destroy()if self.pageScope then self.pageScope:close()end if self.modalScope then self.modalScope:close()end self.scope:close()if self.gui then self.gui:Destroy()end end return
Window end
-- BF_TOOLKIT_ENTRYPOINT
local __bf_ok,__bf_app,__bf_reason=pcall(function()return __require("Entry").run(__bf_notice)end)if not __bf_ok then __bf_notice("LOI ENTRY: "..__bf_string(__bf_app))if type(warn)
=="function"then pcall(warn,"[BF-ENTRY] "..__bf_string(__bf_app))end return nil,__bf_app end return __bf_app,__bf_reason
-- BF_TOOLKIT_END_0_5_5
