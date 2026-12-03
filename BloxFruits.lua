-- BF ONEFILE: all existing modules included; no external files or downloads.
-- Names and string literals preserved; only whitespace/comments compacted.
local function __bf_string(value)local ok,text=pcall(tostring,value)return ok and text or"Unprintable error; inspect executor output"end local function __bf_notice(message,callback
)local ok,reason=pcall(function()local payload={Title="BF Toolkit 0.2.2",Text=__bf_string(message),Duration=20}if callback then payload.Button1,payload.Button2,payload.Callback="MO MENU"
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
)local Fruit=__require("features/Fruit")local Stats=__require("features/Stats")local Travel=__require("features/Travel")local Window=__require("ui/Window")local Pages=__require("ui/Pages"
)local EvidenceStore=__require("evidence/Store")local Recorder=__require("evidence/Recorder")local ClientReady=__require("platform/ClientReady")local Main={}function Main.start(
env,ready,progress)progress=progress or function()end local runtime={now=os.clock,defer=task.defer,wait=task.wait,cancel=task.cancel}ready=ready or ClientReady.await(game,runtime,
progress,20)runtime=ready.runtime if env.BF_TOOLKIT_INSTANCE and type(env.BF_TOOLKIT_INSTANCE.destroy)=="function"then env.BF_TOOLKIT_INSTANCE:destroy()end progress("services")
local player,playerGui=ready.player,ready.playerGui local app={env=env,runtime=runtime,player=player,playerGui=playerGui,http=game:GetService("HttpService"),input=game:GetService("UserInputService"
),scope=Scope.new(),config=Config.new(),destroyed=false}function app:destroy()if self.destroyed then return end self.destroyed=true if self.scheduler then pcall(function()self.
scheduler:destroy()end)end if self.effects then pcall(function()self.effects:destroy()end)end self.scope:close()if self.ui then pcall(function()self.ui:destroy()end)end if self.
env.BF_TOOLKIT_INSTANCE==self then self.env.BF_TOOLKIT_INSTANCE=nil end end local success,result=pcall(function()progress("features")app.capabilities=Capabilities.detect(env,app.
input)app.adapter=Adapter.new(env.BF_TOOLKIT_ADAPTER,game.PlaceId)app.budget=Budget.new(app.config)app.gateway=Gateway.new(runtime,app.adapter,app.budget)app.scheduler=Scheduler.
new(runtime,app.gateway)app.evidence=EvidenceStore.new()app.recorder=Recorder.new(game,player,runtime.now)app.scheduler:register("capture",{requires={},timeout=15,run=function(ctx
)local request=assert(ctx.memory.captureRequest,"Thiếu yêu cầu chụp")ctx:status("Đọc dữ liệu",request.label,"","Không gọi remote")local frame=app.recorder:capture(ctx,request.
options)ctx:check()local captureId=app.evidence:put(request.label,frame)app.notify("Đã lưu snapshot "..request.label.." #"..captureId..": "..frame.nodes.." đối tượng")return{state
="completed",done=true,reason="Đã chụp "..frame.nodes.." đối tượng; chưa xác minh automation"}end})function app:beginCapture(label,options)local job=self.scheduler.jobs.capture if
job.enabled then return false,"Đang có yêu cầu chụp; hãy chờ hoặc Dừng tất cả"end job.memory.captureRequest={label=label,options=options or{}}return self.scheduler:enable("capture"
)end app.storage=Storage.new(env,app.http,app.config)app.effects=Effects.new({game:GetService("Workspace"),game:GetService("Lighting")},runtime)app.movement=Movement.new(player,
game:GetService("PathfindingService"))app.combat=Combat.new(app)app.notify=function(message)if app.ui then app.ui:notify(message)end end function app:setConfig(key,value)local ok,
reason=self.config:set(key,value)if not ok then self.notify(reason)end return ok,reason end app.config.changed=function(key)app.scheduler:stopAll("Cấu hình đã thay đổi; bật lại tác vụ khi sẵn sàng"
)if key=="settings.lowEffects"or key=="*"then app.effects:set(app.config:get("settings.lowEffects"))end end app.scheduler:register("farm",Farm.definition(app))for _,kind in ipairs({"combat"
,"boss","materials"})do app.scheduler:register(kind,Hunts.definition(app,kind))end app.scheduler:register("race",Race.definition(app))for _,kind in ipairs({"raid","events"})do app
.scheduler:register(kind,Expeditions.definition(app,kind))end app.scheduler:register("fruit",Fruit.definition(app))app.scheduler:register("stats",Stats.definition(app))app.
scheduler:register("travel",Travel.definition(app))progress("window")app.ui=Window.new(app)progress("pages")Pages.mount(app,app.ui)progress("events")local uiAt=0 app.scope:connect(
ready.runService.Heartbeat,function()app.scheduler:tick()if runtime.now()-uiAt>=0.2 then app.ui:update();uiAt=runtime.now()end end)app.scope:connect(player.CharacterRemoving,
function()app.scheduler:respawn()app.notify("Đã hủy điều khiển cũ; chờ hồi sinh và đọc lại trạng thái. Lệnh chưa rõ kết quả vẫn bị khóa.")end)local bootPlace=game.PlaceId app.
scope:connect(game:GetPropertyChangedSignal("PlaceId"),function()if game.PlaceId~=bootPlace then app.scheduler:stopAll("PlaceId thay đổi; cần nạp adapter đúng Sea")end end)app.ui:
update()env.BF_TOOLKIT_INSTANCE=app return app end)if not success then app:destroy();error("BF Toolkit không khởi động: "..tostring(result))end return result end return Main end
__modules["combat/Combat"]=function()local Common=__require("features/Common")local Combat={}Combat.__index=Combat Combat.requires={"target.inspect","combat.resolve","combat.attack"
,"combat.approach"}function Combat.new(app)return setmetatable({app=app,nextSkill={}},Combat)end function Combat:equip(name)local player=self.app.player local humanoid=player.
Character and player.Character:FindFirstChildOfClass("Humanoid")if not humanoid or humanoid.Health<=0 then return false,"Chờ hồi sinh"end local backpack=player:
FindFirstChildOfClass("Backpack")local found local containers={player.Character}if backpack then table.insert(containers,backpack)end for _,parent in ipairs(containers)do for _,
child in ipairs(parent:GetChildren())do if child:IsA("Tool")and child.Name==name then found=child;break end end if found then break end end if not found then return false,"Thiếu Tool: "
..tostring(name)end if found.Parent~=player.Character then humanoid:EquipTool(found)end return found.Parent==player.Character,"Tool chưa được trang bị"end function Combat:engage(
ctx,targetId)local app=self.app local target=ctx:call("target.inspect",{id=targetId})if not target.exists then return Common.wait("Mất mục tiêu; sẽ chọn lại",2)end assert(target.
isNPC==true,"Mục tiêu chưa được xác nhận là NPC PvE")if target.alive==false then return Common.cycle("Đã đọc xác nhận mục tiêu hết HP",1)end assert(type(target.health)=="number"
and type(target.maxHealth)=="number"and target.maxHealth>0,"Thiếu HP mục tiêu")local category=app.config:get("combat.mastery")local finishing=target.health/target.maxHealth*100<=
app.config:get("combat.finishAt")local resolved=ctx:call("combat.resolve",{weapon=app.config:get("combat.weapon"),category=category,finishing=finishing})if resolved.ready~=true
then return Common.wait(resolved.reason or"Vũ khí/mastery chưa sẵn sàng")end assert(type(resolved.tool)=="string","Adapter không trả tên Tool chính xác")local equipped,reason=self
:equip(resolved.tool)if not equipped then return Common.wait(reason)end ctx:status("Chiến đấu",target.label or tostring(targetId),tostring(target.health).."/"..tostring(target.
maxHealth),"Đang tiếp cận")local approach=ctx:call("combat.approach",{target=targetId})if approach.inRange~=true then return Common.wait(approach.reason or"Chưa vào tầm chiến đấu"
,1)end Common.action(ctx,"combat.attack",{target=targetId,tool=resolved.tool,category=category})if app.config:get("combat.skills")then local skills=ctx:call("combat.skills",{tool=
resolved.tool,target=targetId})local chosen={}for key in string.gmatch(string.upper(app.config:get("combat.skillKeys")),"[%w]+")do chosen[key]=true end for _,skill in ipairs(
skills)do local skillId=resolved.tool..":"..tostring(skill.id)if chosen[skill.key]and skill.unlocked==true and skill.ready==true and type(skill.cooldown)=="number"and skill.
cooldown>=0 and app.runtime.now()>=(self.nextSkill[skillId]or 0)then self.nextSkill[skillId]=app.runtime.now()+math.max(skill.cooldown,0.5)Common.action(ctx,"combat.cast",{target=
targetId,tool=resolved.tool,skill=skill.id})break end end end ctx:sleep(app.config:get("combat.interval"))local after=ctx:call("target.inspect",{id=targetId})if after.exists and
after.alive==false then return Common.cycle("Đã xác nhận mục tiêu bị hạ",1)end if not after.exists then return Common.wait("Mục tiêu biến mất; chờ tiến độ nhiệm vụ xác nhận",1)end
return Common.wait("Đang chiến đấu; chưa xác nhận hoàn thành",0.5,type(after.health)=="number"and after.health<target.health)end return Combat end __modules["core/Adapter"]=
function()local Adapter={}Adapter.__index=Adapter local modes={["player.snapshot"]="read",["quest.inspect"]="read",["quest.accept"]="write",["quest.claim"]="write",["target.select"
]="read",["target.inspect"]="read",["combat.resolve"]="read",["combat.attack"]="write",["combat.approach"]="write",["combat.skills"]="read",["combat.cast"]="write",["hunt.inspect"
]="read",["hunt.acceptQuest"]="write",["race.inspect"]="read",["race.step"]="write",["race.purchase"]="spend",["raid.inspect"]="read",["raid.step"]="write",["raid.purchase"]="spend"
,["raid.awakening"]="read",["raid.awaken"]="spend",["event.inspect"]="read",["event.step"]="write",["event.purchase"]="spend",["fruit.scan"]="read",["fruit.inspect"]="read",["fruit.pickup"
]="write",["fruit.store"]="write",["stats.inspect"]="read",["stats.allocate"]="spend",["travel.inspect"]="read",["travel.arrived"]="read",["travel.transition"]="write",}Adapter.
modes=modes function Adapter.new(definition,placeId)local self=setmetatable({methods={},catalog={},reason="Chưa có adapter Blox Fruits xác thực"},Adapter)if definition==nil then
return self end if type(definition)~="table"or definition.version~=1 or type(definition.methods)~="table"or type(definition.places)~="table"or not table.find({1,2,3},definition.
places[placeId])then self.reason="Adapter sai version hoặc chưa xác nhận PlaceId hiện tại"return self end if type(definition.evidence)~="string"or#definition.evidence<8 then self.
reason="Adapter thiếu nguồn dữ liệu kiểm chứng"return self end self.catalog=definition.catalog or{}self.sea=definition.places[placeId]for name,method in pairs(definition.methods)
do if type(name)=="string"and type(method)=="table"and type(method.run)=="function"and type(method.evidence)=="string"and#method.evidence>=8 and modes[name]==method.mode then self
.methods[name]=method end end self.reason="Adapter đã được khai báo; chưa đồng nghĩa đã kiểm thử trong game"return self end function Adapter:check(names)local missing={}for _,name
in ipairs(names)do if not self.methods[name]then table.insert(missing,name)end end if#missing>0 then return false,"Thiếu dữ liệu/API: "..table.concat(missing,", ")end return true
end function Adapter:options(catalogName)local result={}for _,item in ipairs(self.catalog[catalogName]or{})do if type(item.id)=="string"then table.insert(result,{value=item.id,
label=item.label or item.id})end end return result end return Adapter end __modules["core/Budget"]=function()local Budget={}Budget.__index=Budget function Budget.new(config)return
setmetatable({config=config,reserved={},uncertain=false},Budget)end function Budget:reserve(category,costs)if self.uncertain then return false,"Có lệnh chưa rõ kết quả; cần đối soát inventory trước"
end if self.config:get("spend."..tostring(category))~=true then return false,"Chưa bật quyền tiêu tài nguyên: "..tostring(category)end if type(costs)~="table"or next(costs)==nil
then return false,"Thiếu báo giá tài nguyên"end for currency,amount in pairs(costs)do local cap=self.config:get("budget."..tostring(currency))if type(amount)~="number"or amount~=
amount or amount<0 or amount%1~=0 or type(cap)~="number"then return false,"Báo giá/đơn vị tài nguyên không hợp lệ"end if(self.reserved[currency]or 0)+amount>cap then return false,"Vượt ngân sách phiên: "
..currency end end for currency,amount in pairs(costs)do self.reserved[currency]=(self.reserved[currency]or 0)+amount end return true end return Budget end __modules["core/Config"
]=function()local Config={}Config.__index=Config Config.VERSION=1 Config.schema={["farm.sea"]={default="Auto",choices={"Auto","1","2","3"}},["combat.weapon"]={default="",kind="string"
},["combat.mastery"]={default="melee",choices={"melee","sword","gun","fruit"}},["combat.finishAt"]={default=25,min=1,max=100},["combat.interval"]={default=0.8,min=0.4,max=5},["combat.skills"
]={default=false},["combat.skillKeys"]={default="Z,X,C",kind="string"},["boss.target"]={default="",kind="string"},["materials.target"]={default="",kind="string"},["materials.count"
]={default=10,min=1,max=10000,integer=true},["race.version"]={default="V3",choices={"V3","V2","V4"}},["raid.target"]={default="",kind="string"},["raid.awaken"]={default=false},["events.target"
]={default="",kind="string"},["fruit.pickup"]={default=false},["fruit.store"]={default=false},["stats.melee"]={default=1,min=0,max=10,integer=true},["stats.defense"]={default=1,
min=0,max=10,integer=true},["stats.sword"]={default=0,min=0,max=10,integer=true},["stats.gun"]={default=0,min=0,max=10,integer=true},["stats.fruit"]={default=1,min=0,max=10,
integer=true},["stats.batch"]={default=3,min=1,max=30,integer=true},["travel.target"]={default="",kind="string"},["travel.timeout"]={default=40,min=5,max=90,integer=true},["settings.lowEffects"
]={default=false},["settings.hotkey"]={default="RightControl",choices={"RightControl","LeftAlt","F8"}},["spend.purchase"]={default=false,session=true},["spend.awakening"]={default
=false,session=true},["spend.race"]={default=false,session=true},["spend.stats"]={default=false,session=true},["budget.Beli"]={default=0,min=0,max=100000000,integer=true},["budget.Fragments"
]={default=0,min=0,max=1000000,integer=true},["budget.Points"]={default=0,min=0,max=10000,integer=true},}local function validate(spec,value)if spec.choices then return table.find(
spec.choices,value)~=nil elseif type(spec.default)=="boolean"then return type(value)=="boolean"elseif spec.kind=="string"then return type(value)=="string"and#value<=128 else
return type(value)=="number"and value==value and value>-math.huge and value<math.huge and value>=spec.min and value<=spec.max and(not spec.integer or value%1==0)end end function
Config.new()local values={}for key,spec in pairs(Config.schema)do values[key]=spec.default end return setmetatable({values=values,changed=nil},Config)end function Config:get(key)
return self.values[key]end function Config:set(key,value)local spec=Config.schema[key]if not spec or not validate(spec,value)then return false,"Giá trị cấu hình không hợp lệ: "..
tostring(key)end self.values[key]=value if self.changed then self.changed(key,value)end return true end function Config:export()local values={}for key,value in pairs(self.values)
do if not Config.schema[key].session then values[key]=value end end return{version=Config.VERSION,values=values}end function Config:import(data)if type(data)~="table"or data.
version~=Config.VERSION or type(data.values)~="table"then return false,"Sai schema/version cấu hình"end for key,value in pairs(data.values)do local spec=Config.schema[key]if not
spec or not validate(spec,value)then return false,"Sai cấu hình: "..tostring(key)end end for key,spec in pairs(Config.schema)do local value=data.values[key]if spec.session then
value=false end if value==nil then value=spec.default end self.values[key]=value end if self.changed then self.changed("*",nil)end return true end return Config end __modules["core/Gateway"
]=function()local Gateway={}Gateway.__index=Gateway function Gateway.new(runtime,adapter,budget)return setmetatable({runtime=runtime,adapter=adapter,budget=budget,nextAt={},
globalAt=0,uncertain=false,audit={}},Gateway)end function Gateway:record(name,state)table.insert(self.audit,{at=self.runtime.now(),name=name,state=state})if#self.audit>100 then
table.remove(self.audit,1)end end function Gateway:invoke(ctx,name,payload)ctx:check()local method=self.adapter.methods[name]assert(method,"Thiếu dữ liệu/API: "..name)if method.
mode~="read"and self.uncertain then error("Khóa ghi: kết quả lệnh trước chưa rõ; cần đối soát")end local tries=method.mode=="read"and 2 or 1 for attempt=1,tries do local delay=
math.max(self.nextAt[name]or 0,self.globalAt)-self.runtime.now()if delay>0 then ctx:sleep(delay,"Giới hạn tần suất: "..name)end ctx:check()local quote if method.mode=="spend"then
assert(type(method.quote)=="function","Thiếu hàm báo giá: "..name)quote=method.quote(payload)assert(type(quote)=="table","Báo giá rỗng")local categories={["race.purchase"]="race",["raid.awaken"
]="awakening",["raid.purchase"]="purchase",["event.purchase"]="purchase",["stats.allocate"]="stats"}if categories[name]then assert(quote.category==categories[name],"Sai nhóm quyền chi tiêu: "
..name)end if name=="stats.allocate"then assert(type(quote.costs)=="table"and quote.costs.Points==payload.points,"Báo giá Points không khớp số phân bổ")end local ok,reason=self.
budget:reserve(quote.category,quote.costs)assert(ok,reason)end local now=self.runtime.now()self.nextAt[name]=now+math.max(0.4,tonumber(method.interval)or 1)self.globalAt=now+0.35
local finished,packed,dispatched=false,nil,false local thread=self.runtime.defer(function()if ctx.cancelled then return end dispatched=true packed=table.pack(pcall(method.run,
payload,ctx))finished=true end)local live=true local function cancelRequest()if not live then return end live=false if not finished then pcall(self.runtime.cancel,thread)if
dispatched and method.mode~="read"then self.uncertain=true self.budget.uncertain=true self:record(name,"uncertain")end end end ctx.scope:add(cancelRequest)local deadline=now+math.
clamp(tonumber(method.timeout)or 8,1,15)while not finished and self.runtime.now()<deadline do ctx:sleep(0.05)end if not finished then cancelRequest()self:record(name,"timeout")if
attempt==tries then error("Timeout API: "..name..(self.uncertain and" (kết quả chưa rõ)"or""))end else live=false ctx:check()if packed[1]and packed[2]~=nil then self:record(name,"returned"
)return packed[2]end self:record(name,"error")if method.mode~="read"then self.uncertain=true self.budget.uncertain=true end if attempt==tries then error("API "..name..": "..
tostring(packed[2]))end end ctx:sleep(0.5*attempt,"Thử đọc lại "..name.." (tối đa 2 lần)")end error("Không có kết quả: "..name)end return Gateway end __modules["core/Scheduler"]=
function()local Scope=__require("core/Scope")local Scheduler={}Scheduler.__index=Scheduler function Scheduler.new(runtime,gateway,onChange)return setmetatable({runtime=runtime,
gateway=gateway,jobs={},order={},serial=0,active=nil,changed=onChange or function()end,destroyed=false},Scheduler)end function Scheduler:notify(job)pcall(self.changed,job)end
function Scheduler:register(id,definition)assert(not self.jobs[id],"Duplicate job: "..id)self.jobs[id]={id=id,definition=definition,enabled=false,state="idle",reason="Chưa bật",
target="",progress="",stage="",memory={},due=0,sequence=0}table.insert(self.order,id)end function Scheduler:enable(id)assert(not self.destroyed,"Scheduler destroyed")local job=
assert(self.jobs[id],"Unknown job")if job.enabled then return true end local ok,reason=self.gateway.adapter:check(job.definition.requires or{})if ok and job.definition.available
then ok,reason=job.definition.available()end if not ok then job.state,job.reason="waiting",reason self:notify(job)return false,reason end self.serial+=1 job.enabled,job.state,job.
reason=true,"starting","Đang xếp hàng"job.sequence,job.due,job.waitSince=self.serial,self.runtime.now(),nil self:notify(job)return true end function Scheduler:disable(id,reason)
local job=self.jobs[id]if not job then return end job.enabled=false if self.active and self.active.job==job then local active=self.active active.ctx.cancelled=true active.ctx.
scope:close()if active.thread then pcall(self.runtime.cancel,active.thread)end self.active=nil end job.state,job.reason="cancelled",reason or"Người dùng dừng"self:notify(job)end
function Scheduler:stopAll(reason)for _,id in ipairs(self.order)do if self.jobs[id].enabled then self:disable(id,reason or"Dừng tất cả")end end end function Scheduler:respawn()if
not self.active then return end local job=self.active.job self:disable(job.id,"Nhân vật mất; chờ hồi sinh")self.serial+=1 job.enabled,job.state,job.due,job.sequence=true,"waiting"
,self.runtime.now()+3,self.serial self:notify(job)end function Scheduler:tick()if self.destroyed then return end if self.active then if self.runtime.now()>=self.active.ctx.
deadline then local job=self.active.job self:disable(job.id,"Quá thời hạn tác vụ; đã hủy")job.state="error"self:notify(job)end return end local chosen for _,id in ipairs(self.
order)do local job=self.jobs[id]if job.enabled and job.due<=self.runtime.now()and(not chosen or job.sequence<chosen.sequence)then chosen=job end end if not chosen then return end
local job=chosen local scheduler=self local ctx={scope=Scope.new(),cancelled=false,deadline=self.runtime.now()+(job.definition.timeout or 100),memory=job.memory}function ctx:check(
)assert(not self.cancelled and job.enabled and not scheduler.destroyed,"Tác vụ đã hủy")assert(scheduler.runtime.now()<self.deadline,"Quá thời hạn tác vụ")end function ctx:status(
stage,target,progress,reason)self:check()job.stage,job.target,job.progress=stage or"",target or"",progress or""job.reason=reason or"Đang xử lý"scheduler:notify(job)end function
ctx:sleep(seconds,reason)self:check()if reason then job.reason=reason;scheduler:notify(job)end local untilTime=scheduler.runtime.now()+math.max(0,seconds)repeat scheduler.runtime.
wait(math.min(0.1,math.max(0.001,untilTime-scheduler.runtime.now())))self:check()until scheduler.runtime.now()>=untilTime end function ctx:call(name,payload)self:check()return
scheduler.gateway:invoke(self,name,payload)end local active={job=job,ctx=ctx}self.active=active job.state,job.reason="running","Đang chạy"self:notify(job)active.thread=self.
runtime.defer(function()local success,outcome=pcall(job.definition.run,ctx)ctx.scope:close()if scheduler.active~=active or ctx.cancelled then return end scheduler.active=nil if
not success then job.enabled,job.state,job.reason=false,"error",tostring(outcome)elseif type(outcome)~="table"or not table.find({"waiting","completed"},outcome.state)then job.
enabled,job.state,job.reason=false,"error","Job không trả về trạng thái hợp lệ"else job.state,job.reason=outcome.state,outcome.reason or""if outcome.done then job.enabled=false
else if outcome.state=="waiting"then if outcome.progressed then job.waitSince=nil end job.waitSince=job.waitSince or scheduler.runtime.now()if scheduler.runtime.now()-job.
waitSince>(job.definition.waitTimeout or 180)then job.enabled,job.state,job.reason=false,"error","Hết hạn chờ: "..job.reason end else job.waitSince=nil end scheduler.serial+=1 job
.sequence=scheduler.serial job.due=scheduler.runtime.now()+math.clamp(outcome.delay or 1,0.5,30)end end scheduler:notify(job)end)end function Scheduler:destroy()self:stopAll("Đã đóng menu"
)self.destroyed=true end return Scheduler end __modules["core/Scope"]=function()local Scope={}Scope.__index=Scope function Scope.new()return setmetatable({closed=false,items={}},
Scope)end function Scope:add(cleanup)assert(type(cleanup)=="function","cleanup must be a function")if self.closed then pcall(cleanup)else table.insert(self.items,cleanup)end
return cleanup end function Scope:connect(signal,callback)local connection=signal:Connect(callback)self:add(function()connection:Disconnect()end)return connection end function
Scope:close()if self.closed then return end self.closed=true for i=#self.items,1,-1 do pcall(self.items[i])end table.clear(self.items)end return Scope end __modules["evidence/BloxProfile"
]=function()local Profile={id="plock-source-323551c-observation-only",source="https://github.com/PlockScripts/BloxFruits/blob/323551c182c71cc4374ffac015ec150068552972/Utils/Module.luau"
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
return Common end __modules["features/Expeditions"]=function()local Common=__require("features/Common")local Expeditions={}function Expeditions.definition(app,kind)local prefix=
kind=="raid"and"raid"or"event"return{requires={"player.snapshot",prefix..".inspect",prefix..".step"},available=function()return Common.selected(app,kind..".target",kind)end,run=
function(ctx)local player,reason=Common.snapshot(ctx)if not player then return Common.wait(reason)end local payload={id=app.config:get(kind..".target"),sea=player.sea}local status
=ctx:call(prefix..".inspect",payload)ctx:status(kind=="raid"and"Raid"or"Sea Event",payload.id,tostring(status.progress or""),status.reason)if status.eligible~=true then return
Common.wait(status.reason or"Chưa đủ điều kiện/vật phẩm",8)end if status.completed==true then if kind=="raid"and app.config:get("raid.awaken")then local ok,missing=app.adapter:
check({"raid.awakening","raid.awaken"})if not ok then return Common.wait(missing)end local awakening=ctx:call("raid.awakening",payload)if awakening.completed==true then return
Common.done("Awakening được xác nhận")end if awakening.eligible~=true then return Common.wait(awakening.reason or"Chưa đủ điều kiện awakening")end assert(app.adapter.methods["raid.awaken"
].mode=="spend","Awakening phải qua budget")assert(Common.validRevision(awakening.revision),"Thiếu revision awakening")Common.once(ctx,"awaken:"..payload.id..":"..tostring(
awakening.revision),"raid.awaken",{id=payload.id,revision=awakening.revision})local after=ctx:call("raid.awakening",payload)if after.completed==true then return Common.done("Đã xác nhận awakening"
)end return Common.wait("Chờ xác nhận awakening; không gửi lại yêu cầu",3)end return Common.done("Đã đọc xác nhận hoàn thành "..payload.id)end if status.manual==true then return
Common.wait("Cần tham gia: "..tostring(status.instructions or status.reason),8)end if status.automatic~=true then return Common.wait("Bước chưa có logic tự động xác thực",8)end
assert(Common.validRevision(status.revision)and type(status.stepId)=="string","Thiếu step/revision")local operation=status.spends==true and prefix..".purchase"or prefix..".step"if
status.spends==true then local ok,missing=app.adapter:check({operation})if not ok then return Common.wait(missing)end assert(app.adapter.methods[operation].mode=="spend","Purchase phải qua budget"
)end Common.once(ctx,prefix..":"..payload.id..":"..tostring(status.revision),operation,{id=payload.id,step=status.stepId,revision=status.revision})local changed=Common.
confirmStage(ctx,prefix..".inspect",payload,status)if changed then ctx.memory.sent=nil end return Common.wait(changed and"Đã xác nhận bước mới; tiếp tục"or"Đợi tiến độ; không gửi trùng lệnh"
,2,changed)end}end return Expeditions end __modules["features/Farm"]=function()local Common=__require("features/Common")local QuestSelector=__require("quests/QuestSelector")local
Combat=__require("combat/Combat")local Farm={}local function findQuest(catalog,id,sea)for _,quest in ipairs(catalog or{})do if quest.id==id and quest.sea==sea then return quest
end end return nil end local function inspect(ctx,id)local status=ctx:call("quest.inspect",{id=id})assert(type(status)=="table"and type(status.eligible)=="boolean"and type(status.
active)=="boolean","quest.inspect thiếu eligible/active")if status.questId~=nil then assert(status.questId==id,"Reader trả trạng thái của quest khác")end return status end local
function conflict(status,id)if status.activeQuestId and status.activeQuestId~=id then return"Đang có quest khác: "..tostring(status.activeQuestId).."; không tự bỏ hoặc ghi đè nhiệm vụ"
end return nil end function Farm.definition(app)local requirements={"player.snapshot","quest.inspect","quest.accept","target.select"}for _,name in ipairs(Combat.requires)do table.
insert(requirements,name)end return{requires=requirements,available=function()if#(app.adapter.catalog.quests or{})==0 then return false,"Thiếu catalog quest theo level và Sea 1/2/3"
end if app.config:get("combat.skills")then return app.adapter:check({"combat.skills","combat.cast"})end return true end,run=function(ctx)local state,reason=Common.snapshot(ctx)if
not state then return Common.wait(reason)end local selectedSea=app.config:get("farm.sea")if selectedSea~="Auto"and tonumber(selectedSea)~=state.sea then return Common.wait("Đang ở Sea "
..state.sea.."; hãy dùng Travel để chuyển Sea trước")end local catalog=app.adapter.catalog.quests if ctx.memory.farmNext then local pending=ctx.memory.farmNext local nextStatus=
inspect(ctx,pending)ctx:status("Đợi nhiệm vụ kế tiếp",pending,"","Đối chiếu lệnh đã gửi, không gửi lại")if nextStatus.active==true and nextStatus.completed~=true and not conflict(
nextStatus,pending)then ctx.memory.farmQuest,ctx.memory.farmNext,ctx.memory.sent=pending,nil,nil return Common.cycle("Đã đọc xác nhận nhiệm vụ kế tiếp",1)end return Common.wait("Chờ xác nhận nhiệm vụ mới; không gửi trùng lệnh nhận"
,3)end local quest if ctx.memory.farmQuest then quest=findQuest(catalog,ctx.memory.farmQuest,state.sea)assert(quest,"Quest đang xử lý đã mất khỏi catalog; không tự đổi nhiệm vụ")
else quest=QuestSelector.choose(catalog,state.sea,state.level)end if not quest then return Common.wait("Chưa có quest xác thực cho cấp "..state.level.." / Sea "..state.sea,10)end
local status=inspect(ctx,quest.id)ctx:status("Nhiệm vụ",quest.label or quest.id,tostring(status.progress or"?").."/"..tostring(status.total or"?"))local mismatch=conflict(status,
quest.id)if mismatch then return Common.wait(mismatch,5)end if status.eligible~=true then return Common.wait(status.reason or"Chưa đủ điều kiện nhận quest")end ctx.memory.
farmQuest=quest.id if status.completed==true then if status.claimRequired==true and status.rewardClaimed~=true then local ready,missing=app.adapter:check({"quest.claim"})if not
ready then return Common.wait(missing)end Common.once(ctx,"claim:"..quest.id,"quest.claim",{id=quest.id})status=inspect(ctx,quest.id)if status.rewardClaimed~=true then return
Common.wait("Đã yêu cầu nhận thưởng; chưa đọc được xác nhận")end elseif status.rewardClaimed~=true then return Common.wait("Chờ xác nhận thưởng/hoàn thành từ game")end assert(
Common.validRevision(status.revision),"Cần revision/instance quest để nhận vòng tiếp theo an toàn")local nextQuest=QuestSelector.choose(catalog,state.sea,state.level)if not
nextQuest then return Common.wait("Đã xác nhận thưởng; chưa có quest tiếp theo đúng level",10)end if nextQuest.id~=quest.id then local nextStatus=inspect(ctx,nextQuest.id)local
nextConflict=conflict(nextStatus,nextQuest.id)if nextConflict and nextStatus.activeQuestId~=quest.id then return Common.wait(nextConflict)end if not nextStatus.eligible then
return Common.wait(nextStatus.reason or"Quest kế tiếp chưa đủ điều kiện")end end ctx.memory.farmNext=nextQuest.id Common.once(ctx,"nextQuest:"..quest.id..":"..tostring(status.
revision)..":"..nextQuest.id,"quest.accept",{id=nextQuest.id})local nextStatus=inspect(ctx,nextQuest.id)if nextStatus.active~=true or nextStatus.completed==true or conflict(
nextStatus,nextQuest.id)then return Common.wait("Chờ xác nhận nhiệm vụ mới; không gửi trùng lệnh nhận",3)end ctx.memory.farmQuest=nextQuest.id ctx.memory.farmNext=nil ctx.memory.
sent=nil return Common.cycle("Thưởng và nhiệm vụ tiếp theo đã được xác nhận",2)end if status.active~=true then Common.once(ctx,"accept:"..quest.id,"quest.accept",{id=quest.id})
status=inspect(ctx,quest.id)if status.active~=true or conflict(status,quest.id)then return Common.wait("Chưa xác nhận đã nhận đúng nhiệm vụ",3)end end local target=ctx:call("target.select"
,{kind="quest",id=quest.id})if not target.id then return Common.wait(target.reason or"Chờ mục tiêu nhiệm vụ xuất hiện",4)end return app.combat:engage(ctx,target.id)end}end return
Farm end __modules["features/Fruit"]=function()local Common=__require("features/Common")local Fruit={}function Fruit.definition(app)return{requires={"player.snapshot","fruit.scan"
},available=function()local needed={}if app.config:get("fruit.pickup")then table.insert(needed,"fruit.pickup");table.insert(needed,"fruit.inspect")end if app.config:get("fruit.store"
)then table.insert(needed,"fruit.store");table.insert(needed,"fruit.inspect")end return app.adapter:check(needed)end,run=function(ctx)local state,reason=Common.snapshot(ctx)if not
state then return Common.wait(reason)end local fruits=ctx:call("fruit.scan",{})assert(type(fruits)=="table","fruit.scan phải trả danh sách")local seen=ctx.memory.seen or{}ctx.
memory.seen=seen local current={}for _,fruit in ipairs(fruits)do assert(type(fruit.id)=="string","Fruit phải có id ổn định trong lần spawn")current[fruit.id]=true if not seen[
fruit.id]then seen[fruit.id]=true app.notify("Phát hiện fruit: "..tostring(fruit.label or fruit.id))end ctx:status("Fruit",fruit.label or fruit.id,tostring(#fruits).." phát hiện")
if app.config:get("fruit.pickup")and fruit.canPickup==true then local status=ctx:call("fruit.inspect",{id=fruit.id})if status.owned~=true then Common.once(ctx,"pick:"..fruit.id,"fruit.pickup"
,{id=fruit.id})end end if app.config:get("fruit.store")then local status=ctx:call("fruit.inspect",{id=fruit.id})if status.owned==true and status.stored~=true and status.canStore==
true then Common.once(ctx,"store:"..fruit.id,"fruit.store",{id=fruit.id})local after=ctx:call("fruit.inspect",{id=fruit.id})if after.stored==true then app.notify("Đã xác nhận cất fruit: "
..tostring(fruit.label or fruit.id))end end end end for id in pairs(seen)do if not current[id]then seen[id]=nil if ctx.memory.sent then ctx.memory.sent["pick:"..id]=nil ctx.memory
.sent["store:"..id]=nil end end end return Common.cycle("Đã quét: "..#fruits.." fruit; nhặt/cất chỉ khi đủ điều kiện",8)end}end return Fruit end __modules["features/Hunts"]=
function()local Common=__require("features/Common")local Combat=__require("combat/Combat")local Hunts={}function Hunts.definition(app,kind)local requires={"player.snapshot","target.select"
,"hunt.inspect"}for _,operation in ipairs(Combat.requires)do table.insert(requires,operation)end return{requires=requires,available=function()if kind~="combat"then local ok,reason
=Common.selected(app,kind..".target",kind)if not ok then return false,reason end end if app.config:get("combat.skills")then return app.adapter:check({"combat.skills","combat.cast"
})end return true end,run=function(ctx)local state,reason=Common.snapshot(ctx)if not state then return Common.wait(reason)end local id=kind=="combat"and app.config:get("combat.mastery"
)or app.config:get(kind..".target")local payload={kind=kind,id=id,sea=state.sea}local hunt=ctx:call("hunt.inspect",payload)if hunt.eligible~=true then return Common.wait(hunt.
reason or"Thiếu điều kiện/vật phẩm")end if hunt.questRequired==true and hunt.questActive~=true then local supported,missing=app.adapter:check({"hunt.acceptQuest"})if not supported
then return Common.wait(missing)end Common.once(ctx,"huntQuest:"..id,"hunt.acceptQuest",payload)local verified=ctx:call("hunt.inspect",payload)if verified.questActive~=true then
return Common.wait("Chưa xác nhận quest của mục tiêu")end ctx.memory.sent=nil end if kind=="materials"then assert(type(hunt.count)=="number","Không có số nguyên liệu từ inventory"
)local desired=app.config:get("materials.count")ctx:status("Thu thập",id,hunt.count.."/"..desired)if hunt.count>=desired then return Common.done("Inventory đã đủ "..desired.." "..
id)end else ctx:status(kind=="boss"and"Theo dõi boss"or"Luyện mastery",id,tostring(hunt.progress or""))end local target=ctx:call("target.select",payload)if not target.id then
return Common.wait(target.reason or"Chờ mục tiêu xuất hiện",5)end return app.combat:engage(ctx,target.id)end}end return Hunts end __modules["features/Race"]=function()local Common
=__require("features/Common")local Race={}function Race.definition(app)return{requires={"player.snapshot","race.inspect"},waitTimeout=300,run=function(ctx)local state,reason=
Common.snapshot(ctx)if not state then return Common.wait(reason)end assert(type(state.race)=="string"and#state.race>0 and type(state.raceVersion)=="number"and state.raceVersion>=1
and state.raceVersion%1==0,"Chưa xác định được race/version")local version=tonumber(string.sub(app.config:get("race.version"),2))if state.raceVersion>=version then return Common.
done("Đã xác nhận "..state.race.." V"..state.raceVersion)end local payload={race=state.race,version=version}local status=ctx:call("race.inspect",payload)assert(type(status)=="table"
,"race.inspect không trả trạng thái hợp lệ")if status.race~=nil then assert(status.race==state.race,"Race thay đổi/reader trả race khác")end if status.version~=nil then assert(
status.version==version,"Reader trả phiên bản race khác")end ctx:status("Race V"..version,state.race.." • "..tostring(status.stepLabel or"Kiểm tra điều kiện"),tostring(status.
progress or""))if status.eligible~=true then return Common.wait(status.reason or"Chưa đủ điều kiện race",10)end assert(type(status.stepId)=="string"and#status.stepId>0 and Common.
validRevision(status.revision),"Thiếu step/revision của nhiệm vụ race")if status.manual==true or status.requiresOtherPlayers==true then return Common.wait("Cần người dùng tham gia: "
..tostring(status.instructions or status.reason or status.stepLabel),10)end if status.automatic~=true then return Common.wait("Bước chưa được xác nhận có thể tự động: "..status.
stepId,10)end local method=status.spends==true and"race.purchase"or"race.step"local ok,missing=app.adapter:check({method})if not ok then return Common.wait(missing)end if status.
spends==true then assert(app.adapter.methods[method].mode=="spend","race.purchase phải đi qua budget")end Common.once(ctx,"race:"..state.race..":"..version..":"..status.stepId..":"
..tostring(status.revision),method,{race=state.race,version=version,step=status.stepId,revision=status.revision})local changed,after=Common.confirmStage(ctx,"race.inspect",payload
,status)if not changed then return Common.wait("Bước đã gửi; chưa thấy tiến độ race thay đổi",5)end ctx.memory.sent=nil return Common.cycle("Tiến độ race đã thay đổi: "..tostring(
after.stepLabel or after.stepId),2)end}end return Race end __modules["features/Stats"]=function()local Common=__require("features/Common")local Stats={}Stats.keys={"melee","defense"
,"sword","gun","fruit"}function Stats.allocate(points,weights,room)assert(type(points)=="number"and points>=0 and points%1==0 and points<math.huge,"Invalid point count")local
result,left={},points for _,key in ipairs(Stats.keys)do local weight,capacity=weights[key],room[key]assert(type(weight)=="number"and weight>=0 and weight<math.huge,"Invalid weight"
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
..payload.id)end if route.mode=="walk"then local ok,message=app.movement:walk(ctx,route.position,app.config:get("travel.timeout"))if not ok then return Common.wait(message,3)end
elseif route.mode=="transition"then local ok,missing=app.adapter:check({"travel.transition"})if not ok then return Common.wait(missing)end Common.once(ctx,"transition:"..payload.
id,"travel.transition",payload)return Common.wait("Đã yêu cầu chuyển khu vực; kiểm tra lại khi tới nơi. Không tự inject lại.",10)else return Common.wait("Route cần phương thức di chuyển chưa được triển khai: "
..tostring(route.mode),10)end local after=ctx:call("travel.arrived",payload)if after.arrived==true then return Common.done("Đã đọc xác nhận đến nơi")end return Common.wait("Đã đi hết route nhưng chưa xác nhận tới địa điểm"
,3)end}end return Travel end __modules["movement/Movement"]=function()local Movement={}Movement.__index=Movement function Movement.new(player,pathfinding)return setmetatable({
player=player,pathfinding=pathfinding},Movement)end function Movement:character()local character=self.player.Character local humanoid=character and character:FindFirstChildOfClass("Humanoid"
)local root=humanoid and humanoid.RootPart if not humanoid or humanoid.Health<=0 or not root then return nil,nil,"Chờ hồi sinh/nhân vật sẵn sàng"end return humanoid,root end
function Movement:walk(ctx,position,timeout)assert(typeof(position)=="Vector3","Đích phải là Vector3 lấy từ adapter xác thực")local humanoid,root,reason=self:character()if not
humanoid then return false,reason end local cancelled=false ctx.scope:add(function()cancelled=true pcall(function()if humanoid.Parent and root.Parent then humanoid:MoveTo(root.
Position)end end)end)local path=self.pathfinding:CreatePath({AgentCanJump=true})ctx.scope:add(function()path:Destroy()end)path:ComputeAsync(root.Position,position)ctx:check()if
path.Status~=Enum.PathStatus.Success then return false,"Không có đường đi; cần route/transport xác thực"end local started=os.clock()for _,waypoint in ipairs(path:GetWaypoints())do
ctx:check()if waypoint.Action==Enum.PathWaypointAction.Jump then humanoid.Jump=true end humanoid:MoveTo(waypoint.Position)local legStart,refresh=os.clock(),os.clock()while(root.
Position-waypoint.Position).Magnitude>3 do if cancelled or humanoid.Health<=0 or self.player.Character~=humanoid.Parent then return false,"Nhân vật chết/đổi"end if os.clock()-
started>timeout or os.clock()-legStart>7 then return false,"Hết thời gian đi bộ/đường bị chặn"end if os.clock()-refresh>3 then humanoid:MoveTo(waypoint.Position);refresh=os.clock(
)end ctx:sleep(0.1)end end return true end return Movement end __modules["platform/BootReport"]=function()local GuiHost=__require("platform/GuiHost")local BootReport={}function
BootReport.show(env,message)local player=game:GetService("Players").LocalPlayer local parent=player and player:FindFirstChildOfClass("PlayerGui")local gui=Instance.new("ScreenGui"
)local connections={}local handle={gui=gui}function handle:destroy()for _,connection in ipairs(connections)do connection:Disconnect()end table.clear(connections)gui:Destroy()end
local function make(class,props)local instance=Instance.new(class)instance.Parent=gui for key,value in pairs(props)do instance[key]=value end return instance end local ok,reason=
pcall(function()gui.Name,gui.ResetOnSpawn,gui.DisplayOrder="BF_Toolkit_BootError",false,10000 local panel=make("Frame",{Size=UDim2.fromScale(0.94,0.72),Position=UDim2.fromScale(
0.03,0.14),BackgroundColor3=Color3.fromRGB(20,25,35),BorderSizePixel=0})local title=make("TextLabel",{Size=UDim2.new(1,-16,0,36),Position=UDim2.fromOffset(8,4),
BackgroundTransparency=1,Text="BF 0.2.2 | LOI KHOI DONG",TextSize=16,TextColor3=Color3.fromRGB(255,150,140),TextWrapped=true})title.Parent=panel local box=make("TextBox",{Position
=UDim2.fromOffset(8,44),Size=UDim2.new(1,-16,1,-96),BackgroundColor3=Color3.fromRGB(30,36,48),TextColor3=Color3.fromRGB(245,245,245),Text=string.sub(message,1,12000),TextSize=13,
TextWrapped=true,MultiLine=true,ClearTextOnFocus=false,TextEditable=false,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top})box.Parent=panel local
copy=make("TextButton",{Position=UDim2.new(0,8,1,-44),Size=UDim2.new(0.5,-12,0,36),Text="Copy loi",TextSize=14})copy.Parent=panel local close=make("TextButton",{Position=UDim2.new(
0.5,4,1,-44),Size=UDim2.new(0.5,-12,0,36),Text="Dong",TextSize=14})close.Parent=panel table.insert(connections,copy.Activated:Connect(function()local copied=type(env.setclipboard)
=="function"and pcall(env.setclipboard,message)copy.Text=copied and"Da copy"or"Khong co clipboard"end))table.insert(connections,close.Activated:Connect(function()handle:destroy()
end))local mounted,mountReason=GuiHost.new(game,env,parent):mount(gui)assert(mounted,mountReason)end)if not ok then handle:destroy();return nil,tostring(reason)end return handle
end return BootReport end __modules["platform/Capabilities"]=function()local Capabilities={}function Capabilities.detect(env,input)local result={touch=input.TouchEnabled,keyboard=
input.KeyboardEnabled,mouse=input.MouseEnabled,api={},inputMode="Unknown",executor="Không cung cấp tên",os="Không suy ra OS từ input"}for _,name in ipairs({"readfile","writefile","isfile"
,"setclipboard","identifyexecutor","gethui"})do result.api[name]=type(env[name])=="function"end if result.api.identifyexecutor then local ok,name,version=pcall(env.
identifyexecutor)if ok then result.executor=tostring(name).." "..tostring(version or"")end end result.inputMode=result.touch and(result.keyboard and"Touch + keyboard"or"Touch")or(
result.keyboard and"Keyboard / mouse"or"Other")result.fileSave=result.api.writefile result.fileLoad=result.api.readfile result.clipboard=result.api.setclipboard return result end
return Capabilities end __modules["platform/ClientReady"]=function()local ClientReady={}function ClientReady.await(dataModel,runtime,progress,timeout)for _,name in ipairs({"now","wait"
,"defer","cancel"})do assert(type(runtime[name])=="function","[BF-RUNTIME] Missing runtime API: "..name)end assert(dataModel,"[BF-CLIENT] Roblox game is unavailable; execute inside a Roblox client"
)local runService=dataModel:GetService("RunService")assert(runService:IsClient(),"[BF-CLIENT] A Roblox client is required (not a server Script)")local players=dataModel:GetService("Players"
)local deadline=runtime.now()+(timeout or 20)local lastStage local function waitFor(stage,reader)if lastStage~=stage then progress(stage);lastStage=stage end repeat local value=
reader()if value then return value end assert(runtime.now()<deadline,"[BF-TIMEOUT] Waited for "..stage.."; join the game fully and execute again")runtime.wait(math.min(0.1,
deadline-runtime.now()))until false end waitFor("game-loaded",function()return dataModel:IsLoaded()end)local player=waitFor("local-player",function()return players.LocalPlayer end
)local playerGui=waitFor("player-gui",function()return player:FindFirstChildOfClass("PlayerGui")end)return{player=player,playerGui=playerGui,runService=runService,runtime=runtime}
end return ClientReady end __modules["platform/Diagnostics"]=function()local Diagnostics={}function Diagnostics.report(app)local tools={}local containers={}if app.player.Character
then table.insert(containers,app.player.Character)end local backpack=app.player:FindFirstChildOfClass("Backpack")if backpack then table.insert(containers,backpack)end for _,parent
in ipairs(containers)do for _,child in ipairs(parent:GetChildren())do if child:IsA("Tool")then table.insert(tools,{name=child.Name,class=child.ClassName})end end end return{schema
=1,toolkit="0.2.2-ui-startup",placeId=game.PlaceId,placeVersion=game.PlaceVersion,universeId=game.GameId,capabilities=app.capabilities,tools=tools,adapter=app.adapter.reason,
gatewayUncertain=app.gateway.uncertain,budgetsReserved=table.clone(app.budget.reserved),testedOnThisExecutor=false,bootstrap=app.env.BF_TOOLKIT_BOOT_LOG,guiHost={label=app.ui.host
.label,attempts=app.ui.host.attempts,visibilityVerified=false},note="Chẩn đoán chỉ đọc; không xác nhận tính tương thích hay cơ chế Blox Fruits."}end function Diagnostics.inspect(
segments)assert(type(segments)=="table"and#segments>0 and#segments<=12,"Đường dẫn cần 1–12 thành phần")local object=game:GetService(segments[1])for i=2,#segments do object=object:
FindFirstChild(segments[i])assert(object,"Không tìm thấy thành phần đường dẫn: "..tostring(segments[i]))end local children={}for i,child in ipairs(object:GetChildren())do if i>200
then break end local row={name=child.Name,class=child.ClassName}if child:IsA("ValueBase")then local ok,value=pcall(function()return child.Value end)if ok and(type(value)=="string"
or type(value)=="number"or type(value)=="boolean")then row.value=value end elseif child:IsA("BasePart")then row.position={child.Position.X,child.Position.Y,child.Position.Z}end
table.insert(children,row)end return{path=segments,class=object.ClassName,children=children,truncated=#object:GetChildren()>200}end return Diagnostics end __modules["platform/Effects"
]=function()local Scope=__require("core/Scope")local Effects={}Effects.__index=Effects function Effects.new(roots,runtime)return setmetatable({roots=roots,runtime=runtime,
originals={},scope=nil,generation=0},Effects)end function Effects:apply(instance)if instance:IsA("ParticleEmitter")or instance:IsA("Trail")or instance:IsA("Beam")or instance:IsA("PostEffect"
)then if self.originals[instance]==nil then self.originals[instance]=instance.Enabled end instance.Enabled=false end end function Effects:set(enabled)self.generation+=1 if self.
scope then self.scope:close();self.scope=nil end if not enabled then for instance,original in pairs(self.originals)do pcall(function()if instance.Parent then instance.Enabled=
original end end)end table.clear(self.originals)return end local generation=self.generation local scope=Scope.new()self.scope=scope for _,root in ipairs(self.roots)do scope:
connect(root.DescendantAdded,function(instance)if generation==self.generation then pcall(function()self:apply(instance)end)end end)scope:connect(root.DescendantRemoving,function(
instance)local original=self.originals[instance]if original~=nil then pcall(function()instance.Enabled=original end)end self.originals[instance]=nil end)local thread=self.runtime.
defer(function()for i,instance in ipairs(root:GetDescendants())do if generation~=self.generation then return end pcall(function()self:apply(instance)end)if i%150==0 then self.
runtime.wait()end end end)scope:add(function()pcall(self.runtime.cancel,thread)end)end end function Effects:destroy()self:set(false)end return Effects end __modules["platform/Environment"
]=function()local Environment={}local function fetch(getter)if type(getter)~="function"then return nil end local ok,value=pcall(getter)return ok and type(value)=="table"and value
or nil end local function read(container,key)if not container then return nil end local ok,value=pcall(function()return container[key]end)if ok then return value end return nil
end function Environment.resolve(getLocal,getShared,fallback)local shared,current=fetch(getShared),fetch(getLocal)local backing=shared or current or fallback or{}local values,
written={},{}return setmetatable({},{__index=function(_,key)if written[key]then return values[key]end local value=read(shared,key)if value==nil then value=read(current,key)end if
value==nil then value=read(fallback,key)end return value end,__newindex=function(_,key,value)written[key],values[key]=true,value pcall(function()backing[key]=value end)end,})end
return Environment end __modules["platform/GuiHost"]=function()local GuiHost={}GuiHost.__index=GuiHost function GuiHost.new(dataModel,env,playerGui)return setmetatable({index=0,
label="unmounted",attempts={},candidates={{label="gethui",get=function()assert(type(env.gethui)=="function","Optional gethui is unavailable")return env.gethui()end},{label="CoreGui"
,get=function()return dataModel:GetService("CoreGui")end},{label="PlayerGui",get=function()return playerGui end},}},GuiHost)end function GuiHost:mount(gui,cycle)self.attempts={}
local original=gui.Parent local start=cycle and self.index or 0 for step=1,#self.candidates do local index=((start+step-1)%#self.candidates)+1 local candidate=self.candidates[
index]local ok,reason=pcall(function()local parent=candidate.get()assert(parent and parent:IsA("Instance"),"UI parent is not an Instance")if cycle and parent==original then return
false end gui.Parent=parent assert(gui.Parent==parent,"UI parent assignment rejected")return true end)if ok and reason then self.index,self.label=index,candidate.label table.
insert(self.attempts,candidate.label..": parent assigned (visibility unverified)")return true,self.label end table.insert(self.attempts,candidate.label..": "..(ok and"same parent"
or tostring(reason)))if gui.Parent~=original then pcall(function()gui.Parent=original end)end end return false,table.concat(self.attempts," | ")end return GuiHost end __modules["platform/Storage"
]=function()local Storage={}Storage.__index=Storage local FILE="BloxFruitsToolkit-config-v1.json"function Storage.new(env,http,config)return setmetatable({env=env,http=http,config
=config},Storage)end function Storage:encode()return self.http:JSONEncode(self.config:export())end function Storage:decode(text)if type(text)~="string"or#text>32768 then return
false,"JSON quá lớn (tối đa 32 KiB)"end local ok,parsed=pcall(function()return self.http:JSONDecode(text)end)if not ok then return false,"JSON không hợp lệ"end return self.config:
import(parsed)end function Storage:save()if type(self.env.writefile)~="function"then return false,"Không hỗ trợ writefile; dùng Xuất JSON"end local ok,err=pcall(function()self.env
.writefile(FILE,self:encode())end)return ok,ok and"Đã lưu cấu hình (không lưu quyền chi tiêu/tác vụ bật)"or tostring(err)end function Storage:load()if type(self.env.readfile)~="function"
then return false,"Không hỗ trợ readfile; dùng Nhập JSON"end local ok,data=pcall(self.env.readfile,FILE)if not ok then return false,"Không đọc được cấu hình: "..tostring(data)end
return self:decode(data)end return Storage end __modules["quests/QuestSelector"]=function()local QuestSelector={}function QuestSelector.choose(catalog,sea,level)local best for _,
quest in ipairs(catalog or{})do if type(quest.id)=="string"and type(quest.minLevel)=="number"and type(quest.maxLevel)=="number"and quest.sea==sea and level>=quest.minLevel and
level<=quest.maxLevel and type(quest.evidence)=="string"and#quest.evidence>=8 then if not best or quest.minLevel>best.minLevel or(quest.minLevel==best.minLevel and quest.id<best.
id)then best=quest end end end return best end return QuestSelector end __modules["ui/Controls"]=function()local Controls={}Controls.__index=Controls Controls.colors={bg=Color3.
fromRGB(14,19,30),panel=Color3.fromRGB(23,31,45),card=Color3.fromRGB(31,42,59),text=Color3.fromRGB(233,239,248),muted=Color3.fromRGB(156,173,195),accent=Color3.fromRGB(63,210,170)
,red=Color3.fromRGB(248,110,121)}function Controls.make(class,props,parent)local object=Instance.new(class)local ok,reason=pcall(function()for key,value in pairs(props or{})do
object[key]=value end object.Parent=parent end)if not ok then object:Destroy();error("UI "..class..": "..tostring(reason),2)end return object end function Controls.round(object,
radius)Controls.make("UICorner",{CornerRadius=UDim.new(0,radius or 8)},object)end function Controls.new(parent,scope,input,search,refresh)return setmetatable({parent=parent,scope=
scope,input=input,search=string.lower(search or""),refresh=refresh,order=0,matches=0},Controls)end function Controls:row(title,height)if self.search~=""and not string.find(string.
lower(title),self.search,1,true)then return nil end self.order+=1 self.matches+=1 local row=Controls.make("Frame",{Name="Control",BackgroundColor3=Controls.colors.card,
BorderSizePixel=0,Size=UDim2.new(1,-4,0,height or 52),LayoutOrder=self.order},self.parent)Controls.round(row)return row end function Controls:label(text,tone)local row=self:row(
text,64)if not row then return end row.BackgroundTransparency=1 Controls.make("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(8,4),Size=UDim2.new(1,-16,1,-8),Text=
text,TextWrapped=true,TextSize=13,Font=Enum.Font.Gotham,TextColor3=tone or Controls.colors.muted,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},
row)end function Controls:button(text,action,danger)local row=self:row(text,46)if not row then return end local button=Controls.make("TextButton",{Size=UDim2.fromScale(1,1),
BackgroundTransparency=1,Text=text,TextSize=14,Font=Enum.Font.GothamMedium,TextColor3=danger and Controls.colors.red or Controls.colors.accent},row)self.scope:connect(button.
Activated,action)end function Controls:toggle(title,getter,setter)local row=self:row(title,54)if not row then return end Controls.make("TextLabel",{BackgroundTransparency=1,
Position=UDim2.fromOffset(12,0),Size=UDim2.new(1,-94,1,0),Text=title,TextWrapped=true,TextSize=13,Font=Enum.Font.GothamMedium,TextColor3=Controls.colors.text,TextXAlignment=Enum.
TextXAlignment.Left},row)local button=Controls.make("TextButton",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-8,0.5,0),Size=UDim2.fromOffset(68,36),BorderSizePixel=0,
TextSize=12,Font=Enum.Font.GothamBold},row)Controls.round(button,9)local function update()local value=getter()button.Text=value and"BẬT"or"TẮT"button.BackgroundColor3=value and
Controls.colors.accent or Controls.colors.panel button.TextColor3=value and Controls.colors.bg or Controls.colors.muted end update()table.insert(self.refresh,update)self.scope:
connect(button.Activated,function()setter(not getter());update()end)end function Controls:dropdown(title,getter,options,setter)local row=self:row(title,78)if not row then return
end Controls.make("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(12,5),Size=UDim2.new(1,-24,0,24),Text=title,TextSize=13,Font=Enum.Font.GothamMedium,TextColor3=
Controls.colors.text,TextXAlignment=Enum.TextXAlignment.Left},row)local selectButton=Controls.make("TextButton",{Position=UDim2.fromOffset(10,32),Size=UDim2.new(1,-20,0,38),
BackgroundColor3=Controls.colors.panel,BorderSizePixel=0,TextSize=13,Font=Enum.Font.Gotham,TextColor3=Controls.colors.accent,TextTruncate=Enum.TextTruncate.AtEnd},row)Controls.
round(selectButton)local choices=type(options)=="function"and options()or options local expanded=false local list=Controls.make("ScrollingFrame",{Position=UDim2.fromOffset(10,76),
Size=UDim2.new(1,-20,0,0),Visible=false,BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y},row)
Controls.make("UIListLayout",{Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder},list)local function update()local label=getter()for _,option in ipairs(choices)do local
value=type(option)=="table"and option.value or option if value==getter()then label=type(option)=="table"and option.label or option end end selectButton.Text=(#choices==0 and"Thiếu catalog xác thực"
or(label==""and"Chọn…"or tostring(label))).."  ▾"end local function collapse()expanded=false list.Visible=false row.Size=UDim2.new(1,-4,0,78)end for i,option in ipairs(choices)do
local value=type(option)=="table"and option.value or option local label=type(option)=="table"and option.label or option local choice=Controls.make("TextButton",{Size=UDim2.new(1,-
4,0,36),Text=tostring(label),TextSize=13,Font=Enum.Font.Gotham,TextColor3=Controls.colors.text,BackgroundColor3=Controls.colors.panel,BorderSizePixel=0,LayoutOrder=i},list)
Controls.round(choice,5)self.scope:connect(choice.Activated,function()setter(value);update();collapse()end)end self.scope:connect(selectButton.Activated,function()if#choices==0
then return end if expanded then collapse();return end expanded=true local height=math.min(#choices*39,156)row.Size=UDim2.new(1,-4,0,82+height)list.Size,list.Visible=UDim2.new(1,-
20,0,height),true end)update()table.insert(self.refresh,update)end function Controls:slider(title,getter,setter,minimum,maximum,step)local row=self:row(title,82)if not row then
return end local label=Controls.make("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(12,4),Size=UDim2.new(1,-24,0,28),TextSize=13,Font=Enum.Font.GothamMedium,
TextColor3=Controls.colors.text,TextXAlignment=Enum.TextXAlignment.Left},row)local hit=Controls.make("TextButton",{Position=UDim2.fromOffset(18,32),Size=UDim2.new(1,-36,0,44),Text
="",BackgroundTransparency=1,AutoButtonColor=false},row)local track=Controls.make("Frame",{Size=UDim2.new(1,0,0,6),Position=UDim2.new(0,0,0.5,-3),BackgroundColor3=Controls.colors.
panel,BorderSizePixel=0},hit)Controls.round(track,3)local fill=Controls.make("Frame",{Size=UDim2.new(),BackgroundColor3=Controls.colors.accent,BorderSizePixel=0},track)Controls.
round(fill,3)local thumb=Controls.make("Frame",{Size=UDim2.fromOffset(20,20),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Controls.colors.accent,BorderSizePixel=0},track)
Controls.round(thumb,10)local function update()local value=getter()local ratio=math.clamp((value-minimum)/(maximum-minimum),0,1)label.Text=title.."  ·  "..string.format(step<1 and"%.1f"
or"%.0f",value)fill.Size=UDim2.new(ratio,0,1,0)thumb.Position=UDim2.fromScale(ratio,0.5)end local active,mouse=nil,false local pending local function move(position)local ratio=
math.clamp((position.X-track.AbsolutePosition.X)/math.max(1,track.AbsoluteSize.X),0,1)pending=math.clamp(minimum+math.floor(((maximum-minimum)*ratio)/step+0.5)*step,minimum,
maximum)label.Text=title.."  ·  "..string.format(step<1 and"%.1f"or"%.0f",pending)fill.Size=UDim2.new(ratio,0,1,0)thumb.Position=UDim2.fromScale(ratio,0.5)end self.scope:connect(
hit.InputBegan,function(input)if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then active,mouse=input,input.UserInputType
==Enum.UserInputType.MouseButton1 move(input.Position)end end)self.scope:connect(self.input.InputChanged,function(input)if active and(input==active or(mouse and input.
UserInputType==Enum.UserInputType.MouseMovement))then move(input.Position)end end)self.scope:connect(self.input.InputEnded,function(input)if active and(input==active or(mouse and
input.UserInputType==Enum.UserInputType.MouseButton1))then active=nil if pending~=nil then setter(pending);pending=nil end update()end end)update()table.insert(self.refresh,
function()if not active then update()end end)end function Controls:inputBox(title,text,callback,multiline)local row=self:row(title,multiline and 160 or 84)if not row then return
nil end Controls.make("TextLabel",{Position=UDim2.fromOffset(10,4),Size=UDim2.new(1,-20,0,24),Text=title,TextSize=13,Font=Enum.Font.Gotham,TextColor3=Controls.colors.text,
TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1},row)local box=Controls.make("TextBox",{Position=UDim2.fromOffset(10,32),Size=UDim2.new(1,-20,1,-40),Text=text or""
,TextSize=12,Font=Enum.Font.Code,TextColor3=Controls.colors.text,BackgroundColor3=Controls.colors.panel,BorderSizePixel=0,ClearTextOnFocus=false,MultiLine=multiline or false,
TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=multiline and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center},row)Controls.round(box,6)if callback
then self.scope:connect(box.FocusLost,function()callback(box.Text)end)end return box end return Controls end __modules["ui/EvidencePage"]=function()local EvidencePage={}function
EvidencePage.mount(app,ui)local pathText=""local function show(title,value)local text=app.http:JSONEncode(value)ui:showText(title,#text<=65536 and text or string.sub(text,1,65536)
.."\n[Hiển thị giới hạn 64 KiB; clipboard/file giữ JSON đầy đủ]")if app.capabilities.clipboard then local ok,err=pcall(app.env.setclipboard,text)ui:notify(ok and"Đã sao chép đầy đủ JSON dữ liệu"
or"Không copy được: "..tostring(err))end end local function capture(label)local options={}if pathText~=""then local ok,path=pcall(function()return app.http:JSONDecode(pathText)end
)if not ok or type(path)~="table"then ui:notify("Đường dẫn phải là mảng JSON hợp lệ");return end options.path=path end local ok,reason=app:beginCapture(label,options)ui:notify(ok
and"Đã xếp hàng chụp "..label.."; có thể hủy bằng Dừng tất cả"or reason)end ui:addPage("capture","Dữ liệu",function(c)c:label("Dữ liệu • Chụp trước/sau một thao tác thủ công, chỉ đọc đối tượng. Không gọi remote, require module game hoặc chạy script từ GitHub."
)c:label("Dữ liệu • Để trống path sẽ dùng các đường dẫn có nguồn công khai và kiểm tra tồn tại. Đây là tham chiếu chưa kiểm thử trong game, không tự mở Auto Farm/V3.")c:inputBox("Dữ liệu • path JSON tùy chọn, ví dụ [\"LocalPlayer\",\"Data\"]"
,pathText,function(text)pathText=text end)c:button("Dữ liệu • chụp TRƯỚC thao tác",function()capture("before")end)c:button("Dữ liệu • chụp SAU thao tác",function()capture("after")
end)c:button("Dữ liệu • so sánh trước / sau",function()local ok,result=pcall(function()return app.evidence:compare("before","after")end)if ok then show("Chênh lệch quan sát",
result)else ui:notify(tostring(result))end end)c:button("Dữ liệu • xuất các snapshot",function()show("Snapshot chỉ đọc",app.evidence:export())end)c:button("Dữ liệu • lưu JSON snapshot vào filesystem executor"
,function()if not app.capabilities.fileSave then ui:notify("Không hỗ trợ writefile; dùng xuất JSON");return end local ok,err=pcall(function()app.env.writefile("BloxFruitsToolkit-evidence-v1.json"
,app.http:JSONEncode(app.evidence:export()))end)ui:notify(ok and"Đã lưu BloxFruitsToolkit-evidence-v1.json"or tostring(err))end)c:label("Dữ liệu • Tối đa 500 đối tượng/lần, giữ 6 snapshot. Tên trùng bị bỏ qua và báo rõ. TextBox, Source, cookie và tham số remote không được thu thập. Nội dung TextLabel chỉ đọc khi bạn chọn path."
)c:label("Dữ liệu • So sánh khác PlaceId/PlaceVersion hoặc khác phạm vi sẽ bị từ chối. Chênh lệch dữ liệu không tự chứng minh hoàn thành quest hay quy tắc race.")end)end return
EvidencePage end __modules["ui/Pages"]=function()local Diagnostics=__require("platform/Diagnostics")local Config=__require("core/Config")local EvidencePage=__require("ui/EvidencePage"
)local Pages={}function Pages.mount(app,ui)local function setting(c,key,title)c:toggle(title,function()return app.config:get(key)end,function(value)app:setConfig(key,value)end)end
local function slider(c,key,title,step)local spec=Config.schema[key]c:slider(title,function()return app.config:get(key)end,function(value)app:setConfig(key,value)end,spec.min,spec
.max,step or 1)end local function dropdown(c,key,title,options)c:dropdown(title,function()return app.config:get(key)end,options or Config.schema[key].choices,function(value)app:
setConfig(key,value)end)end local function catalog(c,key,title,name)dropdown(c,key,title,app.adapter:options(name))end local function feature(c,id,title)c:toggle(title,function()
return app.scheduler.jobs[id].enabled end,function(enabled)if enabled then local ok,reason=app.scheduler:enable(id)if not ok then ui:notify(reason)end else app.scheduler:disable(
id)end end)local job=app.scheduler.jobs[id]local ok,reason=app.adapter:check(job.definition.requires or{})if not ok then c:label(reason)end end local function export(title,data)
local text=app.http:JSONEncode(data)ui:showText(title,text)if app.capabilities.clipboard then local ok=pcall(app.env.setclipboard,text)ui:notify(ok and"Đã sao chép JSON"or"Clipboard bị từ chối; JSON hiện trên màn hình"
)end end ui:addPage("Overview","Tổng quan",function(c)c:label("Bản 0.2.2 • Có thông báo khởi động và đổi nơi gắn menu. Chưa có adapter Blox Fruits đủ chứng cứ để tự farm/V3. Không tải mã ngoài hoặc báo thành công giả."
)c:label("Thiết bị: "..app.capabilities.inputMode.." | Executor tự khai báo: "..app.capabilities.executor)c:button("Chẩn đoán: xuất báo cáo chỉ đọc",function()export("Chẩn đoán",
Diagnostics.report(app))end)c:button("Làm mới danh sách Tool",function()ui:render();ui:notify("Đã đọc Tool của nhân vật")end)c:label("Tìm kiếm không dấu/tiếng Anh: Farm, Combat, Boss, Materials, Race, Raid, Events, Fruit, Stats, Travel, Settings. Tìm có dấu theo tên hiển thị cũng được."
)c:label("Một bộ điều phối chia lượt cho mọi tính năng. Đổi cấu hình dừng tác vụ. Khi mất nhân vật, bộ điều phối hủy điều khiển cũ, giữ giao dịch chờ xác nhận và đợi hồi sinh.")c:
button("Dừng tất cả tác vụ",function()app.scheduler:stopAll();ui:notify("Đã dừng tất cả")end,true)end)EvidencePage.mount(app,ui)ui:addPage("farm","Farm",function(c)feature(c,"farm"
,"Auto Farm • nhận quest, đánh và xác nhận tiến độ")dropdown(c,"farm.sea","Auto Farm • Sea")c:label("Auto Farm: thiếu bảng quest/level/Sea hoặc cơ chế xác thực thì không bắt đầu. Sea 1/2/3 dùng cùng thuật toán; dữ liệu từng Sea phải bổ sung riêng."
)end)ui:addPage("combat","Combat",function(c)feature(c,"combat","Combat PvE • luyện mastery")local tools={}local backpack=app.player:FindFirstChildOfClass("Backpack")local
containers={}if app.player.Character then table.insert(containers,app.player.Character)end if backpack then table.insert(containers,backpack)end local seen={}for _,parent in
ipairs(containers)do for _,child in ipairs(parent:GetChildren())do if child:IsA("Tool")and not seen[child.Name]then table.insert(tools,child.Name);seen[child.Name]=true end end
end dropdown(c,"combat.weapon","Combat • vũ khí trong Backpack/Character",tools)c:button("Combat • trang bị Tool đã chọn",function()if app.scheduler.active then ui:notify("Hãy dừng tác vụ trước khi trang bị thủ công"
);return end local ok,reason=app.combat:equip(app.config:get("combat.weapon"))ui:notify(ok and"Đã xác nhận Tool được trang bị"or reason)end)dropdown(c,"combat.mastery","Combat • loại mastery"
)slider(c,"combat.finishAt","Combat • đổi sang vũ khí mastery khi HP %")slider(c,"combat.interval","Combat • khoảng cách đòn đánh (giây)",0.1)setting(c,"combat.skills","Combat • dùng kỹ năng theo cooldown xác thực"
)c:inputBox("Combat • phím kỹ năng, ngăn bằng dấu phẩy",app.config:get("combat.skillKeys"),function(text)app:setConfig("combat.skillKeys",text)end)c:label("Trang bị dùng API Tool chuẩn. Sát thương, phân loại mastery, unlock và kỹ năng cần adapter; không giả định Tool:Activate làm Blox Fruits mất HP."
)end)ui:addPage("boss","Boss",function(c)feature(c,"boss","Boss • theo dõi spawn và chiến đấu")catalog(c,"boss.target","Boss • mục tiêu","boss")end)ui:addPage("materials","Materials"
,function(c)feature(c,"materials","Materials • thu thập nguyên liệu")catalog(c,"materials.target","Materials • loại nguyên liệu","materials")slider(c,"materials.count","Materials • tổng số muốn có trong inventory"
)end)ui:addPage("race","Race",function(c)feature(c,"race","Race • Auto V3 / V2 / V4 theo bước xác thực")dropdown(c,"race.version","Race • phiên bản đích")c:label("Race V3 được ưu tiên mặc định. V2/V4 không được coi là tự động toàn bộ. Bước manual hoặc cần người khác sẽ hiển thị hướng dẫn và nhường bộ điều phối."
)end)ui:addPage("raid","Raid",function(c)feature(c,"raid","Raid • tiến trình và điều kiện")catalog(c,"raid.target","Raid • loại raid","raid")setting(c,"raid.awaken","Raid • thử awakening khi đủ điều kiện"
)c:label("Awakening còn cần bật quyền tiêu tài nguyên và ngân sách trong Settings. Lệnh không có báo giá sẽ bị chặn.")end)ui:addPage("events","Sea Events",function(c)feature(c,"events"
,"Sea Events • điều kiện và tiến trình")catalog(c,"events.target","Sea Events • mục tiêu","events")end)ui:addPage("fruit","Fruit",function(c)feature(c,"fruit","Fruit • theo dõi và thông báo phát hiện"
)setting(c,"fruit.pickup","Fruit • cho phép nhặt khi có thể")setting(c,"fruit.store","Fruit • cho phép cất khi có thể")end)ui:addPage("stats","Stats",function(c)feature(c,"stats","Stats • tự phân bổ điểm theo tỷ lệ"
)for _,key in ipairs({"melee","defense","sword","gun","fruit"})do slider(c,"stats."..key,"Stats • tỷ lệ "..key)end slider(c,"stats.batch","Stats • tối đa điểm mỗi lượt")c:label("Stats: số lượng là tỷ lệ trọng số. Phải bật quyền stats và budget.Points. Chỉ xác nhận hoàn tất khi từng stat đã tăng đúng số điểm."
)end)ui:addPage("travel","Travel",function(c)feature(c,"travel","Travel • đi tới đảo / NPC / địa điểm")catalog(c,"travel.target","Travel • địa điểm có Sea trong tên","travel")
slider(c,"travel.timeout","Travel • thời gian đi bộ tối đa (giây)")c:label("Travel: đi bộ bằng PathfindingService. Chuyển Sea cần adapter xác thực. Không tự reinject khi sang máy chủ; mở bản chạy lại nếu phiên script bị mất."
)end)local importText,inspectPath="",""ui:addPage("Settings","Settings",function(c)setting(c,"settings.lowEffects","Settings • giảm particle / trail / beam / post-effect")dropdown(
c,"settings.hotkey","Settings • phím ẩn/hiện trên PC")c:label("Quyền chi tiêu mặc định tắt; không lưu quyền này vào JSON. Ngân sách tính tổng đã giữ chỗ trong phiên, không tự hoàn lại khi mất phản hồi."
)for _,key in ipairs({"purchase","awakening","race","stats"})do setting(c,"spend."..key,"Settings • cho phép chi tiêu "..key)end for _,key in ipairs({"Beli","Fragments","Points"})
do c:inputBox("Settings • ngân sách phiên "..key,tostring(app.config:get("budget."..key)),function(text)app:setConfig("budget."..key,tonumber(text))end)end c:button("Settings • lưu cấu hình"
,function()local _,reason=app.storage:save();ui:notify(reason)end)c:button("Settings • khôi phục cấu hình",function()app.scheduler:stopAll("Nạp cấu hình")local ok,reason=app.
storage:load();ui:notify(ok and"Đã khôi phục cấu hình; tác vụ vẫn tắt"or reason);ui:render()end)c:button("Settings • xuất JSON cấu hình",function()export("Cấu hình",app.config:
export())end)c:inputBox("Settings • dán JSON cấu hình",importText,function(text)importText=text end,true)c:button("Settings • nhập JSON đã dán",function()app.scheduler:stopAll("Nhập cấu hình"
)local ok,reason=app.storage:decode(importText);ui:notify(ok and"Đã nhập cấu hình"or reason);ui:render()end)c:inputBox("Diagnostics • đường dẫn JSON, ví dụ [\"Workspace\"]",
inspectPath,function(text)inspectPath=text end)c:button("Diagnostics • đọc tối đa 200 con của đường dẫn",function()local ok,result=pcall(function()return Diagnostics.inspect(app.
http:JSONDecode(inspectPath))end)if ok then export("Đối tượng chỉ đọc",result)else ui:notify(tostring(result))end end)c:button("Settings • báo cáo API / budget / phiên bản",
function()export("Chẩn đoán",Diagnostics.report(app))end)c:button("Settings • đóng và giải phóng toàn bộ menu",function()app:destroy()end,true)end)ui:render()end return Pages end
__modules["ui/Window"]=function()local Scope=__require("core/Scope")local Controls=__require("ui/Controls")local GuiHost=__require("platform/GuiHost")local Window={}Window.__index
=Window local make,colors=Controls.make,Controls.colors local stateNames={idle="Chưa bật",starting="Bắt đầu",running="Đang chạy",waiting="Đang chờ",completed="Hoàn thành lượt",
error="Lỗi",cancelled="Đã hủy"}function Window.new(app)local self=setmetatable({app=app,scope=Scope.new(),pageScope=nil,refresh={},pages={},selected="Overview",lastToast="v0.2.2 • Menu đã khởi tạo; automation cần adapter"
,hidden=false},Window)app.ui=self local gui=make("ScreenGui",{Name="BF_Toolkit_Stage2",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=100000,
IgnoreGuiInset=false,Enabled=true},nil)self.gui=gui self.host=GuiHost.new(game,app.env,app.playerGui)pcall(function()gui.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets end)local
screen=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1},gui)self.screen=screen local panel=make("Frame",{Name="Window",Size=UDim2.fromOffset(640,590),Position=
UDim2.fromOffset(20,20),BackgroundColor3=colors.bg,BorderSizePixel=0,ClipsDescendants=true,Active=true},screen)self.panel=panel Controls.round(panel,12)make("UIStroke",{Color=
Color3.fromRGB(54,71,92),Thickness=1},panel)local header=make("Frame",{Size=UDim2.new(1,0,0,44),BackgroundColor3=colors.panel,BorderSizePixel=0},panel)make("TextLabel",{Position=
UDim2.fromOffset(12,0),Size=UDim2.new(1,-190,1,0),Text="BF / TOOLKIT",BackgroundTransparency=1,TextColor3=colors.text,Font=Enum.Font.GothamBold,TextSize=15,TextXAlignment=Enum.
TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},header)local stop=make("TextButton",{Position=UDim2.new(1,-176,0,5),Size=UDim2.fromOffset(126,34),Text="DỪNG TẤT CẢ",
BackgroundColor3=Color3.fromRGB(65,34,45),TextColor3=colors.red,Font=Enum.Font.GothamBold,TextSize=12,BorderSizePixel=0},header)Controls.round(stop)local minimize=make("TextButton"
,{Position=UDim2.new(1,-45,0,4),Size=UDim2.fromOffset(40,36),Text="−",TextSize=24,Font=Enum.Font.Gotham,BackgroundTransparency=1,TextColor3=colors.text},header)self.status=make("TextLabel"
,{Position=UDim2.fromOffset(12,50),Size=UDim2.new(1,-24,0,76),BackgroundTransparency=1,Text="",TextSize=12,Font=Enum.Font.Gotham,TextColor3=colors.muted,TextXAlignment=Enum.
TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true},panel)self.tabs=make("ScrollingFrame",{Position=UDim2.fromOffset(8,128),Size=UDim2.new(1,-16,0,40),
BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,ScrollingDirection=Enum.ScrollingDirection.X,AutomaticCanvasSize=Enum.AutomaticSize.X,CanvasSize=UDim2.new()},panel
)make("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},self.tabs)self.search=make("TextBox",{Position=UDim2.
fromOffset(10,174),Size=UDim2.new(1,-20,0,34),BackgroundColor3=colors.panel,Text="",PlaceholderText="Tìm chức năng trong mọi tab…",ClearTextOnFocus=false,TextSize=13,Font=Enum.
Font.Gotham,TextColor3=colors.text,PlaceholderColor3=colors.muted,BorderSizePixel=0},panel)Controls.round(self.search)self.content=make("ScrollingFrame",{Position=UDim2.fromOffset(
10,216),Size=UDim2.new(1,-20,1,-251),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,
ScrollingDirection=Enum.ScrollingDirection.Y},panel)self.footer=make("TextLabel",{Position=UDim2.new(0,12,1,-29),Size=UDim2.new(1,-24,0,24),BackgroundTransparency=1,TextSize=11,
Font=Enum.Font.Gotham,TextColor3=colors.accent,TextTruncate=Enum.TextTruncate.AtEnd,TextXAlignment=Enum.TextXAlignment.Left},panel)self.floating=make("TextButton",{Position=UDim2.
fromOffset(12,100),Size=UDim2.fromOffset(52,52),Text="BF",TextSize=18,Font=Enum.Font.GothamBold,TextColor3=colors.bg,BackgroundColor3=colors.accent,BorderSizePixel=0,Visible=false
},screen)Controls.round(self.floating,20)self.scope:connect(stop.Activated,function()app.scheduler:stopAll();self:notify("Đã dừng mọi tác vụ")end)self.scope:connect(minimize.
Activated,function()self:setHidden(true)end)self.scope:connect(self.floating.Activated,function()if not self.draggedFloat then self:setHidden(false)end end)self:drag(header,panel,
false)self:drag(self.floating,self.floating,true)self.scope:connect(app.input.InputBegan,function(input,processed)if processed or app.input:GetFocusedTextBox()then return end if
app.input.KeyboardEnabled and input.KeyCode==Enum.KeyCode[app.config:get("settings.hotkey")]then self:setHidden(not self.hidden)end end)local function resize()local area=screen.
AbsoluteSize panel.Size=UDim2.fromOffset(math.min(650,math.max(260,area.X-16)),math.min(650,math.max(300,area.Y-16)))self:clamp(panel)self:clamp(self.floating)end self.scope:
connect(screen:GetPropertyChangedSignal("AbsoluteSize"),resize)self.scope:connect(self.search:GetPropertyChangedSignal("Text"),function()self:render()end)local mounted,reason=self
.host:mount(gui)assert(mounted,"[BF-GUI] "..reason)resize()return self end function Window:recover(cycle)local ok,reason=true,self.host.label if cycle or not self.gui.Parent then
ok,reason=self.host:mount(self.gui,cycle)end self.gui.Enabled=true self:setHidden(false)self.panel.Position=UDim2.fromOffset(8,8)self:clamp(self.panel)return ok,reason end
function Window:clamp(object)local area,size=self.screen.AbsoluteSize,object.AbsoluteSize object.Position=UDim2.fromOffset(math.clamp(object.Position.X.Offset,0,math.max(0,area.X-
size.X)),math.clamp(object.Position.Y.Offset,0,math.max(0,area.Y-size.Y)))end function Window:drag(handle,target,floating)local active,mouse,start,origin self.scope:connect(handle
.InputBegan,function(input)if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then active,mouse,start,origin=input,input.
UserInputType==Enum.UserInputType.MouseButton1,input.Position,target.Position if floating then self.draggedFloat=false end end end)self.scope:connect(self.app.input.InputChanged,
function(input)if active and(input==active or(mouse and input.UserInputType==Enum.UserInputType.MouseMovement))then local delta=input.Position-start if floating and delta.
Magnitude>6 then self.draggedFloat=true end target.Position=UDim2.fromOffset(origin.X.Offset+delta.X,origin.Y.Offset+delta.Y)self:clamp(target)end end)self.scope:connect(self.app.
input.InputEnded,function(input)if input==active or(mouse and input.UserInputType==Enum.UserInputType.MouseButton1)then active,mouse=nil,false end end)end function Window:
setHidden(value)self.hidden=value self.panel.Visible,self.floating.Visible=not value,value end function Window:notify(message)self.lastToast=tostring(message)self.footer.Text=self
.lastToast end function Window:addPage(id,title,render)table.insert(self.pages,{id=id,title=title,render=render})local button=make("TextButton",{Size=UDim2.fromOffset(math.max(70,
#title*7+16),34),BackgroundColor3=colors.panel,Text=title,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=colors.text,BorderSizePixel=0,LayoutOrder=#self.pages},self.tabs)
Controls.round(button,7)self.pages[#self.pages].button=button self.scope:connect(button.Activated,function()self.selected=id if self.search.Text~=""then self.search.Text=""else
self:render()end end)end function Window:render()if self.pageScope then self.pageScope:close()end self.pageScope,self.refresh=Scope.new(),{}self.content:ClearAllChildren()make("UIListLayout"
,{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder},self.content)local controls=Controls.new(self.content,self.pageScope,self.app.input,self.search.Text,self.refresh)for
_,page in ipairs(self.pages)do page.button.TextColor3=page.id==self.selected and colors.accent or colors.text if self.search.Text~=""or self.selected==page.id then page.render(
controls)end end if controls.matches==0 then controls.search="";controls:label("Không có chức năng phù hợp từ khóa.")end self.content.CanvasPosition=Vector2.zero end function
Window:update()for _,fn in ipairs(self.refresh)do pcall(fn)end local selectedJob=self.app.scheduler.jobs[self.selected]local active=self.app.scheduler.active local job=active and
active.job or selectedJob if job then self.status.Text=(stateNames[job.state]or job.state).."  •  "..job.id.." / "..job.stage.."\nMục tiêu: "..job.target.."  |  Tiến độ: "..job.
progress.."\n"..string.sub(job.reason,1,260)else self.status.Text="GIAI ĐOẠN 2  •  "..self.app.capabilities.inputMode.."\n"..self.app.adapter.reason.."\nDelta Android/iOS và PC: chưa kiểm thử trực tiếp."
end self.footer.Text=self.lastToast end function Window:showText(title,text)if self.modal then self.modal:Destroy()end local modal=make("Frame",{Position=UDim2.fromScale(0.04,0.08
),Size=UDim2.fromScale(0.92,0.84),BackgroundColor3=colors.panel,BorderSizePixel=0,ZIndex=20,Active=true},self.screen)self.modal=modal Controls.round(modal)make("TextLabel",{
Position=UDim2.fromOffset(12,5),Size=UDim2.new(1,-64,0,36),Text=title,BackgroundTransparency=1,TextColor3=colors.text,Font=Enum.Font.GothamBold,TextSize=14,ZIndex=21},modal)local
scroll=make("ScrollingFrame",{Position=UDim2.fromOffset(12,48),Size=UDim2.new(1,-24,1,-60),BackgroundColor3=colors.bg,BorderSizePixel=0,ScrollBarThickness=4,CanvasSize=UDim2.new()
,AutomaticCanvasSize=Enum.AutomaticSize.Y,ZIndex=21},modal)make("TextBox",{Position=UDim2.fromOffset(4,4),Size=UDim2.new(1,-12,0,100),Text=text,AutomaticSize=Enum.AutomaticSize.Y,
MultiLine=true,ClearTextOnFocus=false,TextWrapped=true,TextEditable=false,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,BackgroundColor3=colors.bg
,TextColor3=colors.text,Font=Enum.Font.Code,TextSize=12,ZIndex=21},scroll)local close=make("TextButton",{Position=UDim2.new(1,-44,0,4),Size=UDim2.fromOffset(40,40),Text="×",
TextSize=24,Font=Enum.Font.Gotham,BackgroundTransparency=1,TextColor3=colors.red,ZIndex=21},modal)close.Activated:Connect(function()modal:Destroy();if self.modal==modal then self.
modal=nil end end)end function Window:destroy()if self.pageScope then self.pageScope:close()end self.scope:close()if self.gui then self.gui:Destroy()end end return Window end
-- BF_TOOLKIT_ENTRYPOINT
local __bf_ok,__bf_app,__bf_reason=pcall(function()return __require("Entry").run(__bf_notice)end)if not __bf_ok then __bf_notice("LOI ENTRY: "..__bf_string(__bf_app))if type(warn)
=="function"then pcall(warn,"[BF-ENTRY] "..__bf_string(__bf_app))end return nil,__bf_app end return __bf_app,__bf_reason
-- BF_TOOLKIT_END_0_2_2
