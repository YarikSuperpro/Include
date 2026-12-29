--!strict
--!optimize 2
--!native
--[[
Copyright 2026 Yarik_superpro

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
	You may obtain a copy of the License at

http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
	See the License for the specific language governing permissions and
		limitations under the License.
]]


local temp = game:GetService("RunService")
if not temp:IsEdit() then return end
if _G.Include then
	warn("[Include] Another Include instance is already running.",script)
	return
end

type Request = {
	position: {
		line: number,
		character: number
	},
	textDocument: {
		document: ScriptDocument?,
		script: LuaSourceContainer?
	}
}
type Response = {
	items:{item}
}
type item = {
	label: string, --The label
	kind: Enum.CompletionItemKind?,
	tags: {Enum.CompletionItemTag}?,
	detail: string?,
	documentation: {
		value: string,
	}?,
	overloads: number?,
	learnMoreLink: string?,
	codeSample: string?,
	preselect: boolean?,
	textEdit:textEdit
}
type line_sequence = {line: number,character: number}
type start_end = {start:line_sequence;["end"]:line_sequence}
type textEdit = {
	newText: string,
	insert: start_end,
	replace: start_end,
}?
local ScriptEditorService = game:GetService("ScriptEditorService")
local Plugin_Unloading = plugin.Unloading
local Once = Plugin_Unloading.Once::index<RBXScriptSignal,"Once">
local AutoCompletionCallback:((Request,Response)->Response)?=nil
do
	local callback=function(request:Request,response:Response):Response
		local complete=AutoCompletionCallback
		return if complete then complete(request,response) else response
	end
	local success,reason=pcall(ScriptEditorService.RegisterAutocompleteCallback,ScriptEditorService,"#Include_YS",5,callback)
	if not success then
		warn("[Include] Autocomplete registration failed: "..tostring(reason),script)
		return
	end
	local callbacks=_G.AutocompleteCallback
	if not callbacks then callbacks={};_G.AutocompleteCallback=callbacks end
	local entry={"#Include_YS",5,callback}
	table.insert(callbacks,entry)
	Once(Plugin_Unloading,function():()
		AutoCompletionCallback=nil
		local index=table.find(callbacks,entry)
		if index then table.remove(callbacks,index) end
		ScriptEditorService:DeregisterAutocompleteCallback("#Include_YS")
	end)
end
local toolbar = plugin:CreateToolbar("Include")
local button = toolbar:CreateButton("Include_OpenUI_Plugin","#Include","rbxassetid://81828355427665","Open UI")

local Widget = plugin:CreateDockWidgetPluginGuiAsync("Include_Plugin_YS",DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Float,false,false,700,500,50,50))
Widget.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
Widget.Title="Include"
button.ClickableWhenViewportHidden=true
local GetRelativeMousePosition = Widget.GetRelativeMousePosition

type LibraryEntry={Title:string,Code:string}
type JSON_Export={Partial:boolean?,Path:string?,Analysis:boolean?,AutoSave:boolean?,VolumeEnabled:boolean?,SoundVolumeMult:number?,SaveDelay:number?,Headers:{LibraryEntry}?,Functions:{LibraryEntry}?,AutoCompleters:{LibraryEntry}?,Linters:{LibraryEntry}?}

local HttpService = game:GetService("HttpService")
local Selection = game:GetService("Selection")
local StudioService = game:GetService("StudioService")
--local ChangeHistoryService = game:GetService("ChangeHistoryService")
local EncodingService = game:GetService("EncodingService")

local PromptImportFileAsync = StudioService.PromptImportFileAsync
local TextService = game:GetService("TextService")
local GetTextSize = TextService.GetTextSize


local Font_ = Font.new("rbxasset://fonts/families/SourceSansPro.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal)
local Color3_White = Color3.new(1,1,1)--255,255,255
local Color3_Black = Color3.new()--0,0,0
local Color3_Red = Color3.new(1)--1,0,0
local UDim2_one = UDim2.fromScale(1,1)
local UDim2_50 = UDim2.fromOffset(50,50)
local Vector2_Half = Vector2.new(0.5,0.5)
local Vector2_50 = Vector2.new(50,50)

local Ok_Pos = UDim2.fromScale(0.5,0.966)
local Ok_Size = UDim2.fromScale(0.3,0.344)
local Vector2_Half_Zero = Vector2.new(0.5)--0.5,0
local UDim2_07__0544 = UDim2.fromScale(0.7,0.544)
local Vector2_Half_One = Vector2.new(0.5,1)







local RegisterScriptAnalysisCallback = ScriptEditorService.RegisterScriptAnalysisCallback
local DeregisterScriptAnalysisCallback = ScriptEditorService.DeregisterScriptAnalysisCallback
--local FinishRecording = ChangeHistoryService.FinishRecording
local Destroy = plugin.Destroy
local GetDescendants = plugin.GetDescendants
local CreatePluginAction = plugin.CreatePluginAction
--local TryBeginRecording = ChangeHistoryService.TryBeginRecording
local IsDescendantOf=plugin.IsDescendantOf
local IsA = plugin.IsA
local GetPropertyChangedSignal = plugin.GetPropertyChangedSignal
local Connect = Plugin_Unloading.Connect::index<RBXScriptSignal,"Connect">
local UpdateSourceAsync = ScriptEditorService.UpdateSourceAsync

local GetScriptDocuments=ScriptEditorService.GetScriptDocuments
local GetSelectedText:index<ScriptDocument,"GetSelectedText">
GetSelectedText = function(document:ScriptDocument):string
	local method=document.GetSelectedText
	GetSelectedText=method
	return method(document)
end::typeof(GetSelectedText)
local GetLine:index<ScriptDocument,"GetLine">
GetLine = function(document:ScriptDocument,line:number?):string
	local method=document.GetLine
	GetLine=method
	return method(document,line)
end::typeof(GetLine)
Connect(button.Click,function():()
	Widget.Enabled=not Widget.Enabled
end)


local FindScriptDocument = ScriptEditorService.FindScriptDocument
local GetEditorSource = ScriptEditorService.GetEditorSource
local Set_Selection =  Selection.Set
local Get_Selection = Selection.Get
local OpenScriptDocumentAsync = ScriptEditorService.OpenScriptDocumentAsync


local JSONDecode = HttpService.JSONDecode
local JSONEncode =  HttpService.JSONEncode


local CompressBuffer = EncodingService.CompressBuffer
local DecompressBuffer = EncodingService.DecompressBuffer
local Base64Decode = EncodingService.Base64Decode
local Base64Encode = EncodingService.Base64Encode

local UserName:string|number = StudioService:GetUserId()

local SetSetting = plugin.SetSetting

if UserName==0 then UserName="Unknown" else
	local Players = game:GetService("Players")
	local GetNameFromUserIdAsync = Players.GetNameFromUserIdAsync::(self: Players, userId: number)->string
	local try,ret = pcall(GetNameFromUserIdAsync,Players,UserName::number)
	if not try then UserName="Failed to load" else UserName=ret end
end

local Studio = ((settings::any)()).Studio::Studio
local StudioTheme = Studio.Theme::StudioTheme
local GetColor = StudioTheme.GetColor
local BorderColor = GetColor(StudioTheme,Enum.StudioStyleGuideColor.Border)
local Tab = GetColor(StudioTheme,Enum.StudioStyleGuideColor.Tab)
local BrightText = GetColor(StudioTheme,Enum.StudioStyleGuideColor.BrightText)
local SelectionColor = GetColor(StudioTheme,Enum.StudioStyleGuideColor.ScriptSelectionBackground)
local DimmedText = GetColor(StudioTheme,Enum.StudioStyleGuideColor.DimmedText)

local BrightText_Header_Labels = {}::{[ImageButton]:TextLabel}

local Hint = Instance.new("Frame") do
	Hint.BackgroundColor3=Tab
	Hint.BorderColor3=GetColor(StudioTheme,Enum.StudioStyleGuideColor.ScriptWhitespace)
	Hint.Size=UDim2.fromOffset(100,16)
	Hint.Visible=false
	Hint.ZIndex=2
	Hint.Parent=Widget
end
--[Children] {
local Label_Hint = Instance.new("TextLabel") do
	Label_Hint.AnchorPoint=Vector2_Half
	Label_Hint.BackgroundTransparency=1
	Label_Hint.Position=UDim2.fromScale(0.5,0.5)
	Label_Hint.Size=UDim2.new(1,-6,1,-6)
	Label_Hint.TextColor3=BrightText
	Label_Hint.TextWrapped=true
	Label_Hint.TextXAlignment=Enum.TextXAlignment.Left
	Label_Hint.TextYAlignment=Enum.TextYAlignment.Top
	Label_Hint.Parent=Hint
end
--}



local HoveredButton:ImageButton?=nil
local PopupDragOwner:ImageButton?=nil
local ClearButtonHover=function():()
	local button=HoveredButton
	if not button then return end
	HoveredButton=nil
	Hint.Visible=false
	button.ImageColor3=Color3_White
end
Connect(Widget.WindowFocusReleased,ClearButtonHover)

local ImageButton_Hover = function(button:ImageButton,HintText:string):()
	local MouseChangedPos = function():()
		if HoveredButton~=button then return end
		local Pos=GetRelativeMousePosition(Widget)
		local X,Y=Pos.X,Pos.Y+16
		local AbsoluteSize=Widget.AbsoluteSize
		local anchorRight=X>AbsoluteSize.X*0.5
		Hint.AnchorPoint=if anchorRight then Vector2.xAxis else Vector2.zero
		local width=if anchorRight then X else AbsoluteSize.X-X
		local bounds=GetTextSize(TextService,HintText,8,Enum.Font.Legacy,Vector2.new(math.max(1,width),math.max(1,AbsoluteSize.Y-Y)))
		Hint.Size=UDim2.fromOffset(bounds.X+6,bounds.Y+6)
		Hint.Position=UDim2.fromOffset(X,Y)
	end
	Connect(button.MouseEnter,function():()
		if PopupDragOwner or HoveredButton==button then return end
		local previous=HoveredButton
		if previous then previous.ImageColor3=Color3_White end
		HoveredButton=button
		button.ImageColor3=DimmedText
		Label_Hint.Text=HintText
		MouseChangedPos()
		Hint.Visible=true
	end)
	Connect(button.MouseMoved,MouseChangedPos)
	local Leave=function():()
		if HoveredButton==button then ClearButtonHover() end
	end
	Connect(button.MouseLeave,Leave)
	Once(button.Destroying,Leave)
end

--YSHD settings and exports use Base64-wrapped Zstd. Bundled defaults are raw YSHD.

--The high bits select the fixed operand width or the dynamic length field.
--#header<ReadYSHDOperand>
--[====[local opcode=buffer.readu8(buff,ptr)
local family=bit32.rshift(opcode,5)
ptr+=1
local size:number
if family<4 then size=bit32.lshift(1,family)
elseif family==7 then size=0
elseif family==4 then size=buffer.readu8(buff,ptr);ptr+=1
elseif family==5 then size=buffer.readu16(buff,ptr);ptr+=2
else size=buffer.readu32(buff,ptr);ptr+=4 end
local ending=ptr+size]====]

--#header<ReplaceLibraryEntry>
--[====[local lower=LibraryLower[kind]
local folded=string.lower(name)
local old=lower[folded]
if old then
 if skipConflicts then continue end
 local rows=LibraryRows[kind]
 local row=rows[old]
 BrightText_Header_Labels[row]=nil
 Destroy(row)
 local view=LibraryEditors[kind][old]
 if view then Destroy(view) end
 rows[old]=nil
 LibrarySources[kind][old]=nil
 lower[folded]=nil
 LibraryCount[kind]-=1
end]====]

--#def_func<LoadYSHDEntries>(mode,_,headers)
--[====[
local inner=headers.ReadYSHDOperand..[=[

local first=ptr
ptr=ending
if opcode<0xC1 or opcode>0xC4 then continue end
local kind=opcode-0xC0
local nameLength=buffer.readu8(buff,first)
local name=buffer.readstring(buff,first+1,nameLength)]=]
if mode=="import" then
	inner..="\ncount+=1\n"..headers.ReplaceLibraryEntry
end
return [=[local ptr=4
local length=buffer.len(buff)
while ptr<length do
	]=]..string.gsub(inner..[=[

RegisterHeader(name,buffer.readstring(buff,first+1+nameLength,ending-first-1-nameLength),kind)]=],"\n","\n\t").."\nend"
]====]

local ReadBinaryLibrary = function(data:string|buffer,transfer:boolean?):(buffer,number,number,number,string,number?)
	local buff=if type(data)=="string" then DecompressBuffer(EncodingService,Base64Decode(EncodingService,buffer.fromstring(data)),Enum.CompressionAlgorithm.Zstd) else data
	if buffer.readu32(buff,0)~=0x44485359 then error("Invalid YSHD signature",0) end
	local delay,flags,volume,syncPath=0,0,0,""
	local mask:number?=nil
	local present=0
	local ptr=4
	local length=buffer.len(buff)
	--Verify the whole stream before the apply pass can replace live data.
	while ptr<length do
		--#include<ReadYSHDOperand>
		local opcode=buffer.readu8(buff,ptr)
		local family=bit32.rshift(opcode,5)
		ptr+=1
		local size:number
		if family<4 then size=bit32.lshift(1,family)
		elseif family==7 then size=0
		elseif family==4 then size=buffer.readu8(buff,ptr);ptr+=1
		elseif family==5 then size=buffer.readu16(buff,ptr);ptr+=2
		else size=buffer.readu32(buff,ptr);ptr+=4 end
		local ending=ptr+size
		--\include
		if ending>length then error("Truncated library opcode operand",0) end
		if opcode==0x21 then
			if not transfer or mask or ptr~=5 then error("Invalid partial YSHD marker",0) end
			mask=buffer.readu16(buff,ptr)
			if mask==0 or mask>1023 then error("Invalid selection mask",0) end
		elseif opcode==1 then delay=buffer.readu8(buff,ptr)+1;present=bit32.bor(present,1)
		elseif opcode==2 then flags=buffer.readu8(buff,ptr);present=bit32.bor(present,14)
		elseif opcode==3 then volume=buffer.readu8(buff,ptr)/255;present=bit32.bor(present,16)
		elseif opcode==0x81 then syncPath=buffer.readstring(buff,ptr,size);present=bit32.bor(present,32)
		elseif opcode>=0xC1 and opcode<=0xC4 then
			local bit=bit32.lshift(64,opcode-0xC1)
			if mask and not bit32.btest(mask,bit) then error("Section outside selection",0) end
			present=bit32.bor(present,bit)
			if size<2 then error("Empty library entry opcode",0) end
			local nameLength=buffer.readu8(buff,ptr)
			if nameLength==0 or nameLength+1>size then error("Invalid library entry name length",0) end
			local name=buffer.readstring(buff,ptr+1,nameLength)
			if not utf8.len(name) or string.find(name,"[\r\n]") or string.find(name,"[<>]") and not string.find("<"..name..">","^%b<>$") then
				error("Invalid library entry name",0)
			end
			if not utf8.len(buffer.readstring(buff,ptr+1+nameLength,size-1-nameLength)) then error("Invalid library entry source",0) end
		end
		ptr=ending
	end
	if mask then
		if bit32.band(mask,63,present)~=bit32.band(mask,63) then error("Missing selected setting",0) end
	elseif transfer and present>0 and bit32.band(present,63)~=63 then mask=present
	elseif delay==0 then error("Missing YSHD save delay",0) end
	if not utf8.len(syncPath) then error("Invalid export path",0) end
	return buff,delay,flags,volume,syncPath,mask
end

--#header<IncludeAPISource>
--[====[local __Include:{RegisterHeader:(name:string,source:string)->();RegisterMacroFunction:(name:string,source:string)->();RegisterAutoCompleter:(name:string,source:string)->();RegisterLinter:(name:string,source:string)->();GetHeader:(name:string)->string?;GetMacroFunction:(name:string)->string?;GetAutoCompleter:(name:string)->string?;GetLinter:(name:string)->string?;ListHeaders:()->{string};ListMacroFunctions:()->{string};ListAutoCompleters:()->{string};ListLinters:()->{string};DeleteHeader:(name:string)->boolean;DeleteMacroFunction:(name:string)->boolean;DeleteAutoCompleter:(name:string)->boolean;DeleteLinter:(name:string)->boolean;Update:(script:LuaSourceContainer)->boolean;UpdateAll:()->(number,number);UpdatePath:()->(number,number);SetPath:(path:string)->boolean;Load:((data:string|LuaSourceContainer)->boolean)&((data:string|LuaSourceContainer,merge:boolean,skipConflicts:boolean?)->boolean);ExportBinary:(selectEditor:boolean?)->string;ExportJSON:(selectEditor:boolean?)->string;yshd_to_json:(data:string)->string;json_to_yshd:(data:string)->string;Save:()->();PromptEraseData:()->()}=_G.Include;if not __Include then local T:{thread}=_G.IncludeWait;if not T then T={};_G.IncludeWait=T end;table.insert(T,coroutine.running());coroutine.yield();__Include=_G.Include::typeof(__Include) end]====]

--#def_func<BuildDefaultYSHD>(mode,_,headers)
--[====[
local test="--[[Hello im a test header]]"
local name="IncludeAPI"
local prefix="YSHD\001\014\002\007\003\255\129\000"..string.pack("<BI4B",0xC1,5+#test,4).."Test"..test
local code=headers.IncludeAPISource
if mode=="api" then
	return "buffer.readstring(DefaultYSHD,"..(#prefix+6+#name)..","..#code..")"
end
local data=prefix..string.pack("<BI4B",0xC1,1+#name+#code,#name)..name..code
return 'buffer.fromstring("'..string.gsub(data,'[%z\001-\031\127-\255\\"]',function(byte)
	return string.format("\\%03d",string.byte(byte))
end)..'")'
]====]

local DefaultYSHD=--[[#func<BuildDefaultYSHD>()]]buffer.fromstring("YSHD\001\014\002\007\003\255\129\000\193!\000\000\000\004Test--[[Hello im a test header]]\193\030\005\000\000\010IncludeAPIlocal __Include:{RegisterHeader:(name:string,source:string)->();RegisterMacroFunction:(name:string,source:string)->();RegisterAutoCompleter:(name:string,source:string)->();RegisterLinter:(name:string,source:string)->();GetHeader:(name:string)->string?;GetMacroFunction:(name:string)->string?;GetAutoCompleter:(name:string)->string?;GetLinter:(name:string)->string?;ListHeaders:()->{string};ListMacroFunctions:()->{string};ListAutoCompleters:()->{string};ListLinters:()->{string};DeleteHeader:(name:string)->boolean;DeleteMacroFunction:(name:string)->boolean;DeleteAutoCompleter:(name:string)->boolean;DeleteLinter:(name:string)->boolean;Update:(script:LuaSourceContainer)->boolean;UpdateAll:()->(number,number);UpdatePath:()->(number,number);SetPath:(path:string)->boolean;Load:((data:string|LuaSourceContainer)->boolean)&((data:string|LuaSourceContainer,merge:boolean,skipConflicts:boolean?)->boolean);ExportBinary:(selectEditor:boolean?)->string;ExportJSON:(selectEditor:boolean?)->string;yshd_to_json:(data:string)->string;json_to_yshd:(data:string)->string;Save:()->();PromptEraseData:()->()}=_G.Include;if not __Include then local T:{thread}=_G.IncludeWait;if not T then T={};_G.IncludeWait=T end;table.insert(T,coroutine.running());coroutine.yield();__Include=_G.Include::typeof(__Include) end")--[[\func]]

local Action_SyncHeaders = CreatePluginAction(plugin,"Include_YS_SyncHeaders","Sync Headers","Sync button keybind.","rbxassetid://93518966918582",true)
local Action_SyncCurrent = CreatePluginAction(plugin,"Include_YS_SyncCurrent","Sync Current Document","Sync only the active script, ignoring the configured path.","rbxassetid://93518966918582",true)
local Action_UpdateHeader = CreatePluginAction(plugin,"Include_YS_UpdateHeader","Update Header","Paste Code button keybind.","rbxassetid://78809717013912",true)


local WIndow_Bar_Color = Color3.new(0.573,0.906,1)
local Window_Font = Font.new("rbxasset://fonts/families/JosefinSans.json",Enum.FontWeight.Bold,Enum.FontStyle.Normal)
local UDim_new_0_2 = UDim.new(0,2)
local UDim_new_0_1 = UDim.new(0,1)
local UDim_new_0_3 = UDim.new(0,3)
local Window_Gradient = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3_White);ColorSequenceKeypoint.new(0.424,Color3.new(0.867,0.867,0.867));ColorSequenceKeypoint.new(1,Color3_White);})
local Window_Bar_Gradient = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.new(0.616,0.616,0.616));ColorSequenceKeypoint.new(0.561,Color3.new(0.475,0.475,0.475));ColorSequenceKeypoint.new(1,Color3_White);})
local UDim2_fromOffset_10_0 = UDim2.fromOffset(10,0)


local AreYouSure_Size = UDim2.fromScale(0.7,0.344)
local AreYouSure_Pos = UDim2.fromScale(0.5,0.034)
local Warning_Pos = UDim2.fromScale(0.081,0.199)
local Warning_Size = UDim2.fromScale(0.128,0.344)




local Main = Instance.new("Frame") do
	Main.BackgroundColor3=GetColor(StudioTheme,Enum.StudioStyleGuideColor.MainBackground)
	Main.BorderSizePixel=0
	Main.Size=UDim2_one
	Main.ZIndex=-10
end
local HeaderViewport = Instance.new("ScrollingFrame")
HeaderViewport.Active=true
HeaderViewport.ClipsDescendants=true
HeaderViewport.ZIndex=2
HeaderViewport.BorderSizePixel=0
HeaderViewport.BackgroundTransparency=1
HeaderViewport.ScrollBarThickness=6
HeaderViewport.ScrollBarImageColor3=BrightText
HeaderViewport.ScrollingDirection=Enum.ScrollingDirection.Y
HeaderViewport.CanvasSize=UDim2.fromOffset(0,114)
HeaderViewport.Parent=Main
local TopBarContent = Instance.new("Frame")
TopBarContent.BackgroundTransparency=1
TopBarContent.Size=UDim2.new(1,0,0,114)
TopBarContent.Parent=HeaderViewport

local Main_MouseMoved = Main.MouseMoved
--[Children] {
local Headers_List = Instance.new("ScrollingFrame") do
	Headers_List.Active=true
	Headers_List.ClipsDescendants=true
	Headers_List.ZIndex=1
	Headers_List.BackgroundTransparency=1
	Headers_List.BorderSizePixel=0
	Headers_List.Position=UDim2.fromOffset(0,85)
	Headers_List.ScrollBarImageTransparency=1
	Headers_List.ScrollBarImageColor3=BrightText
	Headers_List.ScrollBarThickness=0
	Headers_List.ScrollingDirection=Enum.ScrollingDirection.Y
	Headers_List.ScrollingEnabled=true
	Headers_List.Size=UDim2.new(1,0,1,-85)
	Headers_List.Parent=Main
end
--[Children] {

--}
--}
local ActionBarBG = Instance.new("ScrollingFrame") do
	ActionBarBG.Active=true
	ActionBarBG.BackgroundColor3=BorderColor
	ActionBarBG.BorderSizePixel=0
	ActionBarBG.Size=UDim2.new(1,0,0,50)
	ActionBarBG.AutomaticCanvasSize=Enum.AutomaticSize.X
	ActionBarBG.CanvasSize=UDim2.new()
	ActionBarBG.ScrollingDirection=Enum.ScrollingDirection.X
	ActionBarBG.ScrollBarThickness=4
	ActionBarBG.ScrollBarImageColor3=BrightText
	ActionBarBG.Parent=TopBarContent
end
local ViewHeader = Instance.new("ImageButton") do
	ViewHeader.BackgroundTransparency=1
	ViewHeader.Image="rbxassetid://92372675813192"
	ViewHeader.Position=UDim2.fromOffset(50,0)
	ViewHeader.Size=UDim2_50
	ViewHeader.Parent=ActionBarBG
	ImageButton_Hover(ViewHeader,"View selected header or function source")
end
local SaveHeader = Instance.new("ImageButton") do
	SaveHeader.BackgroundTransparency=1
	SaveHeader.Image="rbxassetid://114795859731835"
	SaveHeader.Position=UDim2.fromOffset(100,0)
	SaveHeader.Size=UDim2_50
	SaveHeader.Parent=ActionBarBG
	ImageButton_Hover(SaveHeader,"Save selected code into the selected header or function")
end

local NewHeader = Instance.new("ImageButton") do
	NewHeader.BackgroundTransparency=1
	NewHeader.Image="rbxassetid://97829650611888"
	NewHeader.Size=UDim2_50
	NewHeader.Parent=ActionBarBG
	ImageButton_Hover(NewHeader,"Create a header or function in the current tab")
end
local DeleteHeader = Instance.new("ImageButton") do
	DeleteHeader.BackgroundTransparency=1
	DeleteHeader.Image="rbxassetid://90311334043956"
	DeleteHeader.Position=UDim2.fromOffset(150,0)
	DeleteHeader.Size=UDim2_50
	DeleteHeader.Parent=ActionBarBG
	ImageButton_Hover(DeleteHeader,"Delete selected library entry")
end
local ScriptAnalisis = Instance.new("ImageButton") do
	ScriptAnalisis.BackgroundTransparency=1
	ScriptAnalisis.Position=UDim2.new(1,-100,0,0)
	ScriptAnalisis.Size=UDim2_50
	ScriptAnalisis.Parent=ActionBarBG
	ImageButton_Hover(ScriptAnalisis,"Toggle directive diagnostics; token correction always stays active")
end


local LoadedYSHD:buffer
local CanSaveSettings:boolean
local SaveDelay:number
local AutoSave:boolean
local ScriptAnalisis_bool:boolean
local VolumeEnabled:boolean
local Path_String:string
local SoundVolumeMult:number
do
	local savedData=plugin:GetSetting("Include_Plugin_YS")
	local success,buff,delay,flags,volume,syncPath=pcall(ReadBinaryLibrary,if savedData==nil or type(savedData)~="string" then DefaultYSHD else savedData)
	CanSaveSettings=success and (savedData==nil or type(savedData)=="string")
	if not CanSaveSettings then
		local reason=if success then "Saved library is not text" else tostring(buff)
		warn("[Include] Saved library retained. Settings writes are paused until a successful Replace import or confirmed reset. Load error: "..reason,script)
		buff,delay,flags,volume,syncPath=ReadBinaryLibrary(DefaultYSHD)
	end
	if savedData==nil then
		--Seed only new installations. Never merge project settings from the distribution.
		local entries=buffer.fromstring(
			"\194\018W\000\000\006struct--!strict\010--!optimize 2\010type Field={name:string,kind:string,nocast:boolean,optional:boolean,index:number,first:number,last:number}\010type Struct={fields:{Field},byName:{[string]:Field}}\010type Token={kind:string,text:string,first:number,last:number,line:number}\010\010--Each line is \034Type Name\034 or \034[n] Type Name\034.[n] claims that key whatever the order;the others take the\010--free keys from 1 in the order written.\034NOCAST\034 in front means no cast is added for that field.\010--\034?\034 in front means a { } may leave the field out,whatever its type.\010--Returns the struct and lint rows.\010local parseStruct=function(text:string):(Struct,{any})\010\009local struct:Struct={fields={},byName={}}\010\009local rows:{any}={}\010\009local claimed:{[number]:Field}={}\010\009local ordered:{Field}={}\010\009local position:number=1\010\009while position<=#text do\010\009\009local newline:number=string.find(text,\034\092n\034,position,true) or #text+1\010\009\009local line:string=string.sub(text,position,newline-1)\010\009\009local body:string=string.gsub(string.gsub(line,\034%-%-.*$\034,\034\034),\034%s+$\034,\034\034)\010\009\009local lead:number=#(string.match(body,\034^%s*\034) or \034\034)\010\009\009local first:number,last:number=position+lead,position+#body-1\010\009\009position=newline+1\010\009\009body=string.sub(body,lead+1)\010\009\009if body==\034\034 then continue end\010\009\009--The tags NOCAST and ? and the claim [n] may come in any order.\010\009\009local typed:string=body\010\009\009local claim:string?=nil\010\009\009local nocast:boolean,optional:boolean=false,false\010\009\009while true do\010\009\009\009local uncast:string?=string.match(typed,\034^NOCAST%s+(.*)$\034)\010\009\009\009if uncast then nocast,typed=true,uncast continue end\010\009\009\009local loose:string?=string.match(typed,\034^%?%s*(.*)$\034)\010\009\009\009if loose then optional,typed=true,loose continue end\010\009\009\009local number:string?,rest:string=string.match(typed,\034^%[(%d+)%]%s*(.*)$\034)\010\009\009\009if number and not claim then claim,typed=number,rest continue end\010\009\009\009break\010\009\009end\010\009\009local kind:string?,name:string?=string.match(typed,\034^(.-)%s+([%a_][%w_]*)$\034)\010\009\009if not kind or not name or kind==\034\034 then\010\009\009\009table.insert(rows,{first,last,Enum.Severity.Error,\034Write a field as: Type Name, or [n] Type Name\034})\010\009\009\009continue\010\009\009end\010\009\009if struct.byName[name] then\010\009\009\009table.insert(rows,{first,last,Enum.Severity.Error,\034Field \034..name..\034 is declared twice\034})\010\009\009\009continue\010\009\009end\010\009\009local field:Field={name=name,kind=kind,nocast=nocast,optional=optional,index=0,first=first,last=last}\010\009\009struct.byName[name]=field\010\009\009table.insert(struct.fields,field)\010\009\009local wanted:number?=tonumber(claim)\010\009\009if wanted and wanted<1 then\010\009\009\009table.insert(rows,{first,last,Enum.Severity.Error,\034Keys start at 1\034})\010\009\009\009table.insert(ordered,field)\010\009\009elseif wanted and claimed[wanted] then\010\009\009\009table.insert(rows,{first,last,Enum.Severity.Warning,\034[\034..wanted..\034] is already claimed by \034..claimed[wanted].name})\010\009\009\009table.insert(ordered,field)\010\009\009elseif wanted then\010\009\009\009field.index=wanted\010\009\009\009claimed[wanted]=field\010\009\009else\010\009\009\009table.insert(ordered,field)\010\009\009end\010\009end\010\009local free:number=1\010\009for _,field in ordered do\010\009\009while claimed[free] do free+=1 end\010\009\009field.index=free\010\009\009claimed[free]=field\010\009end\010\009return struct,rows\010end\010\010local SYMBOLS:{string}={\034...\034,\034..=\034,\034//=\034,\034::\034,\034==\034,\034~=\034,\034<=\034,\034>=\034,\034..\034,\034//\034,\034+=\034,\034-=\034,\034*=\034,\034/=\034,\034%=\034,\034^=\034,\034->\034}\010--Comments are tokens,so a field anchor can be found;blanks are not.\010local lex=function(text:string):{Token}\010\009local tokens:{Token}={}\010\009local position:number,line:number=1,1\010\009local longEnd=function(open:number):number?\010\009\009local level:string?=string.match(text,\034^%[(=*)%[\034,open)\010\009\009if not level then return nil end\010\009\009local _,finish=string.find(text,\034]\034..level..\034]\034,open+#level+2,true)\010\009\009return finish or #text\010\009end\010\009--One brace depth for every interpolation that is open.\010\009local braces:{number}={}\010\009while position<=#text do\010\009\009local char:string=string.sub(text,position,position)\010\009\009if string.match(char,\034%s\034) then\010\009\009\009if char==\034\092n\034 then line+=1 end\010\009\009\009position+=1\010\009\009\009continue\010\009\009end\010\009\009local kind:string,last:number=\034symbol\034,position\010\009\009if string.sub(text,position,position+1)==\034--\034 then\010\009\009\009kind=\034comment\034\010\009\009\009last=longEnd(position+2) or ((string.find(text,\034\092n\034,position,true) or #text+1)-1)\010\009\009elseif char==\034`\034 or char==\034}\034 and braces[#braces]==0 then\010\009\009\009--The text between expressions.What follows one is a \034chunk\034,so it never reads as a call argument.\010\009\009\009if char==\034}\034 then kind=\034chunk\034;table.remove(braces) else kind=\034string\034 end\010\009\009\009local scan:number=position+1\010\009\009\009while scan<=#text do\010\009\009\009\009local found:string=string.sub(text,scan,scan)\010\009\009\009\009if found==\034\092\092\034 then\010\009\009\009\009\009scan=if string.sub(text,scan+1,scan+2)==\034u{\034 then (string.find(text,\034}\034,scan+3,true) or #text)+1 else scan+2\010\009\009\009\009\009continue\010\009\009\009\009end\010\009\009\009\009if found==\034{\034 then table.insert(braces,0) break end\010\009\009\009\009if found==\034`\034 then break end\010\009\009\009\009scan+=1\010\009\009\009end\010\009\009\009last=math.min(scan,#text)\010\009\009elseif char==\034\092\034\034 or char==\034'\034 then\010\009\009\009kind=\034string\034\010\009\009\009local scan:number=position+1\010\009\009\009while scan<=#text do\010\009\009\009\009local found:string=string.sub(text,scan,scan)\010\009\009\009\009if found==\034\092\092\034 then scan+=2 continue end\010\009\009\009\009if found==char or found==\034\092n\034 then break end\010\009\009\009\009scan+=1\010\009\009\009end\010\009\009\009last=math.min(scan,#text)\010\009\009elseif char==\034[\034 and longEnd(position) then\010\009\009\009kind=\034string\034\010\009\009\009last=longEnd(position)::number\010\009\009elseif string.match(char,\034[%a_]\034) then\010\009\009\009kind=\034name\034\010\009\009\009local _,finish=string.find(text,\034^[%w_]+\034,position)\010\009\009\009last=finish::number\010\009\009elseif string.match(char,\034%d\034) or char==\034.\034 and string.match(text,\034^%.%d\034,position) then\010\009\009\009kind=\034number\034\010\009\009\009local _,finish=string.find(text,\034^[%w_%.]+\034,position)\010\009\009\009last=finish::number\010\009\009else\010\009\009\009if braces[#braces] then\010\009\009\009\009if char==\034{\034 then braces[#braces]+=1 elseif char==\034}\034 then braces[#braces]-=1 end\010\009\009\009end\010\009\009\009for _,symbol in SYMBOLS do\010\009\009\009\009if string.sub(text,position,position+#symbol-1)==symbol then last=position+#symbol-1 break end\010\009\009\009end\010\009\009end\010\009\009local word:string=string.sub(text,position,last)\010\009\009table.insert(tokens,{kind=kind,text=word,first=position,last=last,line=line})\010\009\009for _ in string.gmatch(word,\034\092n\034) do line+=1 end\010\009\009position=last+1\010\009end\010\009return tokens\010end\010\010local anchorName=function(token:Token?):string?\010\009return if token and token.kind==\034comment\034 then string.match(token.text,\034^%-%-%[%[%s*([%a_][%w_]*)%s*%]%]$\034) else nil\010end\010local nextCode=function(tokens:{Token},index:number):number\010\009index+=1\010\009while tokens[index] and tokens[index].kind==\034comment\034 do index+=1 end\010\009return index\010end\010--An \034if\034 after one of these is an expression,which has no \034end\034.\010local BEFORE_EXPRESSION:{[string]:boolean}={[\034=\034]=true,[\034(\034]=true,[\034,\034]=true,[\034{\034]=true,[\034[\034]=true,[\034return\034]=true,[\034and\034]=true,[\034or\034]=true,[\034not\034]=true,[\034..\034]=true,[\034+\034]=true,[\034-\034]=true,[\034*\034]=true,[\034/\034]=true,[\034==\034]=true,[\034~=\034]=true,[\034<\034]=true,[\034>\034]=true,[\034<=\034]=true,[\034>=\034]=true}\010--The first token of each entry of the constructor opened at open,and where it closes if it does.\010local entries=function(tokens:{Token},open:number):({number},number?)\010\009local starts:{number}={}\010\009local depth:number,blocks:number=1,0\010\009local previous:string,fresh:boolean=\034{\034,true\010\009local index:number=nextCode(tokens,open)\010\009while tokens[index] do\010\009\009local word:string=tokens[index].text\010\009\009if fresh and word~=\034}\034 then table.insert(starts,index) end\010\009\009fresh=false\010\009\009if word==\034function\034 then blocks+=1\010\009\009elseif blocks>0 and (word==\034do\034 or word==\034if\034 and not BEFORE_EXPRESSION[previous]) then blocks+=1\010\009\009elseif blocks>0 and word==\034end\034 then blocks-=1\010\009\009elseif word==\034{\034 or word==\034(\034 or word==\034[\034 then depth+=1\010\009\009elseif word==\034}\034 or word==\034)\034 or word==\034]\034 then\010\009\009\009depth-=1\010\009\009\009if depth==0 then return starts,index end\010\009\009elseif (word==\034,\034 or word==\034;\034) and depth==1 and blocks==0 then fresh=true end\010\009\009previous=word\010\009\009index=nextCode(tokens,index)\010\009end\010\009return starts,nil\010end\010--The \034{\034 given to the variable named at index on its own line,if any.\010local constructorAt=function(tokens:{Token},index:number):number?\010\009local scan:number=index+1\010\009while tokens[scan] and tokens[scan].line==tokens[index].line do\010\009\009if tokens[scan].text==\034=\034 then\010\009\009\009local open:number=nextCode(tokens,scan)\010\009\009\009return if tokens[open] and tokens[open].text==\034{\034 then open else nil\010\009\009end\010\009\009scan+=1\010\009end\010\009return nil\010end\010local findHeader=function(name:string,first:{[string]:string}?,second:{[string]:string}?):string?\010\009local wanted:string=string.lower(name..\034_struct\034)\010\009for _,set in {first or {},second or {}} do\010\009\009for key,text in set do\010\009\009\009if string.lower(key)==wanted then return text end\010\009\009end\010\009end\010\009return nil\010end\010local STATEMENT_WORDS:{[string]:boolean}={[\034do\034]=true,[\034then\034]=true,[\034else\034]=true,[\034repeat\034]=true,[\034;\034]=true}\010local OPERATOR_WORDS:{[string]:boolean}={[\034and\034]=true,[\034or\034]=true,[\034not\034]=true,[\034return\034]=true,[\034local\034]=true,[\034if\034]=true,[\034while\034]=true,[\034until\034]=true,[\034elseif\034]=true,[\034in\034]=true}\010local WRITES:{[string]:boolean}={[\034=\034]=true,[\034+=\034]=true,[\034-=\034]=true,[\034*=\034]=true,[\034/=\034]=true,[\034//=\034]=true,[\034%=\034]=true,[\034^=\034]=true,[\034..=\034]=true}\010local CLOSERS:{[string]:string}={[\034(\034]=\034)\034,[\034[\034]=\034]\034,[\034{\034]=\034}\034,[\034<\034]=\034>\034}\010\010return function(value:string?,headers:{[string]:string},local_headers:{[string]:string},global_functions:any,local_functions:any,env:any,returns:boolean):(string?,{any}?)\010\009if not value then return nil end\010\009local rows:{any}={}\010\009local tokens:{Token}=lex(value)\010\009local parsed:{[string]:Struct|boolean}={}\010\009local fieldAt=function(struct:Struct,key:number):Field?\010\009\009for _,field in struct.fields do\010\009\009\009if field.index==key then return field end\010\009\009end\010\009\009return nil\010\009end\010\009local structOf=function(name:string):Struct?\010\009\009local known=parsed[name]\010\009\009if known==nil then\010\009\009\009local text:string?=findHeader(name,local_headers,headers)\010\009\009\009known=if text then (parseStruct(text)) else false\010\009\009\009parsed[name]=known\010\009\009end\010\009\009return if known then known::Struct else nil\010\009end\010\009--The next or previous token that is not a comment.\010\009local step=function(index:number,direction:number):number\010\009\009index+=direction\010\009\009while tokens[index] and tokens[index].kind==\034comment\034 do index+=direction end\010\009\009return index\010\009end\010\009local word=function(index:number):string\010\009\009return if tokens[index] then tokens[index].text else \034\034\010\009end\010\009--Past a balanced pair starting at index,or index when there is none.\010\009local skipPair=function(index:number):number\010\009\009local open:string=word(index)\010\009\009local close:string=CLOSERS[open]\010\009\009local depth:number=0\010\009\009while tokens[index] do\010\009\009\009if word(index)==open then depth+=1\010\009\009\009elseif word(index)==close then\010\009\009\009\009depth-=1\010\009\009\009\009if depth==0 then return step(index,1) end\010\009\009\009end\010\009\009\009index=step(index,1)\010\009\009end\010\009\009return index\010\009end\010\009--The token after the type written after \034::\034.\010\009local skipType:(number)->number\010\009skipType=function(index:number):number\010\009\009while true do\010\009\009\009if word(index)==\034(\034 then\010\009\009\009\009index=skipPair(index)\010\009\009\009\009if word(index)==\034->\034 then return skipType(step(index,1)) end\010\009\009\009elseif word(index)==\034{\034 then\010\009\009\009\009index=skipPair(index)\010\009\009\009elseif word(index)==\034typeof\034 then\010\009\009\009\009index=skipPair(step(index,1))\010\009\009\009elseif tokens[index] and tokens[index].kind~=\034comment\034 then\010\009\009\009\009local name:Token=tokens[index]\010\009\009\009\009index=step(index,1)\010\009\009\009\009while word(index)==\034.\034 do index=step(step(index,1),1) end\010\009\009\009\009if word(index)==\034<\034 and tokens[index].first==tokens[index-1].last+1 and name.kind==\034name\034 then index=skipPair(index) end\010\009\009\009end\010\009\009\009while word(index)==\034?\034 do index=step(index,1) end\010\009\009\009if word(index)~=\034|\034 and word(index)~=\034&\034 then return index end\010\009\009\009index=step(index,1)\010\009\009end\010\009end\010\009local startsStatement=function(index:number):boolean\010\009\009local before:number=step(index,-1)\010\009\009local token:Token?=tokens[before]\010\009\009if not token or STATEMENT_WORDS[token.text] then return true end\010\009\009--Right after the \034{\034 of an interpolation is an expression.\010\009\009if (token.kind==\034string\034 or token.kind==\034chunk\034) and string.sub(token.text,-1)==\034{\034 then return false end\010\009\009if token.line==tokens[index].line or OPERATOR_WORDS[token.text] then return false end\010\009\009return token.kind~=\034symbol\034 or token.text==\034)\034 or token.text==\034]\034 or token.text==\034}\034\010\009end\010\009--Whether the expression from index to the token at after is assigned to,alone or in a list.\010\009local assigned=function(index:number,after:number):boolean\010\009\009if WRITES[word(after)] then return true end\010\009\009if word(after)~=\034,\034 then return false end\010\009\009local scan:number=after\010\009\009while word(scan)==\034,\034 do\010\009\009\009scan=step(scan,1)\010\009\009\009if not tokens[scan] or tokens[scan].kind~=\034name\034 then return false end\010\009\009\009scan=step(scan,1)\010\009\009\009while word(scan)==\034.\034 or word(scan)==\034[\034 do\010\009\009\009\009scan=if word(scan)==\034.\034 then step(step(scan,1),1) else skipPair(scan)\010\009\009\009end\010\009\009end\010\009\009if word(scan)~=\034=\034 then return false end\010\009\009--The list must begin its statement,or these are arguments.\010\009\009local back:number=index\010\009\009while word(step(back,-1))==\034,\034 do\010\009\009\009back=step(step(back,-1),-1)\010\009\009\009while word(back)==\034]\034 or word(step(back,-1))==\034.\034 do back=step(step(back,-1),-1) end\010\009\009end\010\009\009return startsStatement(back)\010\009end\010\010\009local bound:{[string]:string}={}\010\009local edits:{{first:number,last:number,text:string}}={}\010\009--Name= and --[[Name]][n]= inside a struct's constructor take the field's current key.\010\009local construct=function(open:number,structName:string):()\010\009\009local struct:Struct?=structOf(structName)\010\009\009if not struct then return end\010\009\009local used:{[string]:boolean}={}\010\009\009--Keys filled by number,and whether something may fill keys this cannot see.\010\009\009local keys:{[number]:boolean}={}\010\009\009local positional:number,unknown:boolean=0,false\010\009\009local starts,closed=entries(tokens,open)\010\009\009for entry,at in starts do\010\009\009\009local token:Token=tokens[at]\010\009\009\009local anchor:string?=anchorName(tokens[at-1])\010\009\009\009local fieldName:string,nameToken:Token,first:number,last:number\010\009\009\009local marked:boolean=false\010\009\009\009if token.text==\034[\034 and anchor and tokens[at+1] and tokens[at+1].kind==\034number\034 and word(at+2)==\034]\034 then\010\009\009\009\009fieldName,nameToken,first,last,marked=anchor,tokens[at-1],token.first,tokens[at+2].last,true\010\009\009\009elseif token.kind==\034name\034 and word(step(at,1))==\034=\034 then\010\009\009\009\009fieldName,nameToken,first,last=token.text,token,token.first,token.last\010\009\009\009elseif token.text==\034[\034 and tokens[at+1] and tokens[at+1].kind==\034number\034 and word(at+2)==\034]\034 and word(step(at+2,1))==\034=\034\010\009\009\009\009and fieldAt(struct,tonumber(word(at+1)) or 0) then\010\009\009\009\009local field:Field=fieldAt(struct,tonumber(word(at+1)) or 0)::Field\010\009\009\009\009fieldName,nameToken,first,last=field.name,tokens[at+1],token.first,tokens[at+2].last\010\009\009\009else\010\009\009\009\009if token.text==\034[\034 then\010\009\009\009\009\009local key:Token?=tokens[at+1]\010\009\009\009\009\009if key and key.kind==\034number\034 and word(at+2)==\034]\034 then\010\009\009\009\009\009\009keys[tonumber(key.text) or 0]=true\010\009\009\009\009\009\009table.insert(rows,{key.first,key.last,Enum.Severity.Error,structName..\034_struct has no field at [\034..key.text..\034]\034})\010\009\009\009\009\009elseif not key or key.kind~=\034string\034 then unknown=true end\010\009\009\009\009else\010\009\009\009\009\009positional+=1\010\009\009\009\009\009keys[positional]=true\010\009\009\009\009\009--A call or \034...\034 at the end can fill several keys.\010\009\009\009\009\009if closed and entry==#starts then\010\009\009\009\009\009\009local last:number=step(closed,-1)\010\009\009\009\009\009\009if word(last)==\034,\034 or word(last)==\034;\034 then last=step(last,-1) end\010\009\009\009\009\009\009if word(last)==\034)\034 or word(last)==\034...\034 then unknown=true end\010\009\009\009\009\009end\010\009\009\009\009end\010\009\009\009\009continue\010\009\009\009end\010\009\009\009local field:Field?=struct.byName[fieldName]\010\009\009\009if not field then\010\009\009\009\009table.insert(rows,{nameToken.first,nameToken.last,Enum.Severity.Error,structName..\034_struct has no field \034..fieldName})\010\009\009\009\009continue\010\009\009\009end\010\009\009\009if used[fieldName] then\010\009\009\009\009table.insert(rows,{nameToken.first,nameToken.last,Enum.Severity.Warning,fieldName..\034 is set twice\034})\010\009\009\009end\010\009\009\009used[fieldName]=true\010\009\009\009local text:string=(if marked then \034\034 else \034--[[\034..fieldName..\034]]\034)..\034[\034..field.index..\034]\034\010\009\009\009if text~=string.sub(value,first,last) then\010\009\009\009\009table.insert(edits,{first=first,last=last,text=text})\010\009\009\009\009if not returns then\010\009\009\009\009\009table.insert(rows,{nameToken.first,nameToken.last,Enum.Severity.Warning,\034Sync to update \034..fieldName})\010\009\009\009\009end\010\009\009\009end\010\009\009end\010\009\009--A constructor still being written is left alone.\010\009\009if not closed or unknown then return end\010\009\009local missing:{string}={}\010\009\009for _,field in struct.fields do\010\009\009\009if not field.optional and not used[field.name] and not keys[field.index] then table.insert(missing,field.name) end\010\009\009end\010\009\009if #missing>0 then\010\009\009\009local message:string=structName..\034_struct is missing \034..table.concat(missing,\034,\034)\010\009\009\009for _,brace in {tokens[open],tokens[closed]} do\010\009\009\009\009table.insert(rows,{brace.first,brace.last,Enum.Severity.Error,message})\010\009\009\009end\010\009\009end\010\009end\010\009local index:number=1\010\009while tokens[index] do\010\009\009local token:Token=tokens[index]\010\009\009local current:number=index\010\009\009index+=1\010\009\009if token.kind~=\034name\034 then continue end\010\009\009local previous:string=word(step(current,-1))\010\009\009if previous==\034.\034 or previous==\034:\034 then continue end\010\009\009local anchor:string?=anchorName(tokens[current+1])\010\009\009if anchor and (previous==\034local\034 or word(step(current,1))==\034:\034) then\010\009\009\009bound[token.text]=anchor\010\009\009\009if not structOf(anchor) then\010\009\009\009\009table.insert(rows,{tokens[current+1].first,tokens[current+1].last,Enum.Severity.Error,\034No header \034..anchor..\034_struct\034})\010\009\009\009end\010\009\009\009local open:number?=constructorAt(tokens,current)\010\009\009\009if open then construct(open,anchor) end\010\009\009\009continue\010\009\009end\010\009\009if previous==\034local\034 then bound[token.text]=nil continue end\010\009\009local structName:string?=bound[token.text]\010\009\009if not structName then continue end\010\009\009if not anchor and word(step(current,1))==\034=\034 then\010\009\009\009local open:number?=constructorAt(tokens,current)\010\009\009\009if open then construct(open,structName) end\010\009\009\009continue\010\009\009end\010\009\009local struct:Struct?=structOf(structName)\010\009\009if not struct then continue end\010\010\009\009local fieldName:string,nameToken:Token,after:number\010\009\009local written:number=0\010\009\009if anchor then\010\009\009\009--Already expanded:Var--[[Field]][n]::Type\010\009\009\009local open:number=step(current,1)\010\009\009\009if word(open)~=\034[\034 or not tokens[open+1] or tokens[open+1].kind~=\034number\034 or word(open+2)~=\034]\034 then continue end\010\009\009\009fieldName,nameToken=anchor,tokens[current+1]\010\009\009\009written=tonumber(word(open+1)) or 0\010\009\009\009after=step(open+2,1)\010\009\009\009if word(after)==\034::\034 then\010\009\009\009\009local past:number=skipType(step(after,1))\010\009\009\009\009local known:Field?=struct.byName[fieldName]\010\009\009\009\009--A cast you wrote on a NOCAST field stays,unless the field is assigned to.\010\009\009\009\009if not (known and known.nocast) or assigned(current,past) then after=past end\010\009\009\009end\010\009\009elseif word(current+1)==\034[\034 and tokens[current+2] and tokens[current+2].kind==\034number\034 and word(current+3)==\034]\034 then\010\009\009\009--A key typed by hand takes the name it has now.\010\009\009\009local key:Token=tokens[current+2]\010\009\009\009local typed:Field?=fieldAt(struct,tonumber(key.text) or 0)\010\009\009\009if not typed then\010\009\009\009\009table.insert(rows,{key.first,key.last,Enum.Severity.Error,structName..\034_struct has no field at [\034..key.text..\034]\034})\010\009\009\009\009continue\010\009\009\009end\010\009\009\009fieldName,nameToken=typed.name,key\010\009\009\009after=step(current+3,1)\010\009\009\009if word(after)==\034::\034 then\010\009\009\009\009local past:number=skipType(step(after,1))\010\009\009\009\009if not typed.nocast or assigned(current,past) then after=past end\010\009\009\009end\010\009\009elseif word(current+1)==\034.\034 and tokens[current+2] and tokens[current+2].kind==\034name\034 then\010\009\009\009fieldName,nameToken=word(current+2),tokens[current+2]\010\009\009\009after=step(current+2,1)\010\009\009else\010\009\009\009continue\010\009\009end\010\009\009local field:Field?=struct.byName[fieldName]\010\009\009if not field then\010\009\009\009table.insert(rows,{nameToken.first,nameToken.last,Enum.Severity.Error,structName..\034_struct has no field \034..fieldName})\010\009\009\009continue\010\009\009end\010\010\009\009--Our own parentheses from an earlier pass are rebuilt,not nested.\010\009\009local first:number,last:number=token.first,tokens[step(after,-1)].last\010\009\009--Only a pair with no comment inside can be one of ours.\010\009\009if word(current-1)==\034(\034 and step(after,-1)==after-1 and anchor and word(after)==\034)\034 then\010\009\009\009local beyond:string=word(step(after,1))\010\009\009\009if beyond==\034.\034 or beyond==\034[\034 or beyond==\034:\034 or beyond==\034(\034 or beyond==\034<\034 or beyond==\034<=\034 then\010\009\009\009\009current=step(current,-1)\010\009\009\009\009first,last=tokens[current].first,tokens[after].last\010\009\009\009\009after=step(after,1)\010\009\009\009end\010\009\009end\010\009\009local following:string=word(after)\010\009\009local suffix:boolean=following==\034.\034 or following==\034[\034 or following==\034:\034 or following==\034(\034 or following==\034{\034\010\009\009\009or following==\034<\034 or following==\034<=\034 or tokens[after]~=nil and tokens[after].kind==\034string\034\010\009\009local cast:string=if field.nocast then \034\034 else \034::\034..field.kind\010\009\009local text:string=token.text..\034--[[\034..field.name..\034]][\034..field.index..\034]\034\010\009\009if assigned(current,after) then\010\009\009\009--Luau cannot cast what it assigns to.\010\009\009elseif cast~=\034\034 and suffix then\010\009\009\009if not startsStatement(current) then text=\034(\034..text..cast..\034)\034 end\010\009\009else\010\009\009\009text..=cast\010\009\009end\010\009\009if text~=string.sub(value,first,last) then\010\009\009\009table.insert(edits,{first=first,last=last,text=text})\010\009\009\009if not returns then\010\009\009\009\009table.insert(rows,{nameToken.first,nameToken.last,Enum.Severity.Warning,\010\009\009\009\009\009if written~=0 and written~=field.index then fieldName..\034 moved to [\034..field.index..\034]:Sync\034\010\009\009\009\009\009elseif anchor and cast~=\034\034 and text==string.sub(value,first,last)..cast then \034Sync to add \034..cast..\034 to \034..fieldName\010\009\009\009\009\009else \034Sync to update \034..fieldName})\010\009\009\009end\010\009\009end\010\009\009index=after\010\009end\010\010\009--Tags are by name,not by scope,so a tagged name must not be declared again.Lint only.\010\009local declared:{number}={}\010\009for at,token in tokens do\010\009\009if token.text==\034for\034 or token.text==\034local\034 and word(step(at,1))~=\034function\034 then\010\009\009\009local name:number=step(at,1)\010\009\009\009while tokens[name] and tokens[name].kind==\034name\034 do\010\009\009\009\009table.insert(declared,name)\010\009\009\009\009local after:number=step(name,1)\010\009\009\009\009if word(after)==\034:\034 then after=skipType(step(after,1)) end\010\009\009\009\009if word(after)~=\034,\034 then break end\010\009\009\009\009name=step(after,1)\010\009\009\009end\010\009\009elseif token.text==\034function\034 then\010\009\009\009local scan:number=step(at,1)\010\009\009\009if word(step(at,-1))==\034local\034 then table.insert(declared,scan) end\010\009\009\009while tokens[scan] and word(scan)~=\034(\034 do\010\009\009\009\009scan=if word(scan)==\034<\034 then skipPair(scan) else step(scan,1)\010\009\009\009end\010\009\009\009scan=step(scan,1)\010\009\009\009while tokens[scan] and word(scan)~=\034)\034 do\010\009\009\009\009if tokens[scan].kind==\034name\034 then table.insert(declared,scan) end\010\009\009\009\009scan=step(scan,1)\010\009\009\009\009if word(scan)==\034:\034 then scan=skipType(step(scan,1)) end\010\009\009\009\009if word(scan)==\034,\034 then scan=step(scan,1) end\010\009\009\009end\010\009\009end\010\009end\010\009local tagged:{[string]:string}={}\010\009for _,at in declared do\010\009\009tagged[word(at)]=tagged[word(at)] or anchorName(tokens[at+1])\010\009end\010\009for _,at in declared do\010\009\009local structName:string?=tagged[word(at)]\010\009\009if structName and anchorName(tokens[at+1])~=structName then\010\009\009\009table.insert(rows,{tokens[at].first,tokens[at].last,Enum.Severity.Error,\010\009\009\009\009word(at)..\034 is tagged \034..structName..\034_struct in this region:use another name\034})\010\009\009end\010\009end\010\010\009local lint:{any}?=if #rows>0 then rows else nil\010\009if not returns then return nil,lint end\010\009--Returning nil would erase the region,so the text always comes back.\010\009table.sort(edits,function(a,b):boolean return a.first<b.first end)\010\009local result:string=value\010\009for position=#edits,1,-1 do\010\009\009local edit=edits[position]\010\009\009result=string.sub(result,1,edit.first-1)..edit.text..string.sub(result,edit.last+1)\010\009end\010\009return result,lint\010end"..
			"\194\029\028\000\000\007Combine--!strict\010--!optimize 2\010type Stage={name:string,args:string?,first:number,last:number,argsFirst:number}\010\010--The close that matches the open at \034from\034,skipping quoted strings.\010local matching=function(text:string,from:number,open:string,close:string):number?\010\009local depth:number,position:number=0,from\010\009while position<=#text do\010\009\009local char:string=string.sub(text,position,position)\010\009\009if char==\034\092\034\034 or char==\034'\034 or char==\034`\034 then\010\009\009\009position+=1\010\009\009\009while position<=#text do\010\009\009\009\009local inner:string=string.sub(text,position,position)\010\009\009\009\009if inner==\034\092\092\034 then position+=1 elseif inner==char then break end\010\009\009\009\009position+=1\010\009\009\009end\010\009\009elseif char==open then\010\009\009\009depth+=1\010\009\009elseif char==close and not (close==\034>\034 and string.sub(text,position-1,position-1)==\034-\034) then\010\009\009\009depth-=1\010\009\009\009if depth==0 then return position end\010\009\009end\010\009\009position+=1\010\009end\010\009return nil\010end\010\010--Returns the stages,then the first problem as {first,last,message}.\010local parseList=function(text:string):({Stage},{any}?)\010\009local stages:{Stage}={}\010\009local position:number=1\010\009while true do\010\009\009position=string.find(text,\034[^%s,]\034,position) or #text+1\010\009\009if position>#text then return stages,nil end\010\009\009if string.sub(text,position,position)~=\034<\034 then return stages,{position,#text,\034Expected <Name>\034} end\010\009\009local close:number?=matching(text,position,\034<\034,\034>\034)\010\009\009if not close then return stages,{position,#text,\034Missing >\034} end\010\009\009local stage:Stage={name=string.sub(text,position+1,close-1),args=nil,first=position,last=close,argsFirst=close+1}\010\009\009position=string.find(text,\034%S\034,close+1) or #text+1\010\009\009if string.sub(text,position,position)==\034(\034 then\010\009\009\009local finish:number?=matching(text,position,\034(\034,\034)\034)\010\009\009\009stage.argsFirst=position+1\010\009\009\009--An unfinished list still completes inside its parentheses.\010\009\009\009stage.args=string.sub(text,position+1,(finish or #text+1)-1)\010\009\009\009table.insert(stages,stage)\010\009\009\009if not finish then return stages,{position,#text,\034Missing )\034} end\010\009\009\009position=finish+1\010\009\009else\010\009\009\009table.insert(stages,stage)\010\009\009end\010\009\009position=string.find(text,\034%S\034,position) or #text+1\010\009\009if position<=#text and string.sub(text,position,position)~=\034,\034 then\010\009\009\009return stages,{position,#text,\034Expected , between entries\034}\010\009\009end\010\009end\010end\010\010--Splits a region or header body that starts with (<a>,<b>) in a long comment of any level,or on a line\010--as --(<a>,<b>) or bare.\010--Returns what comes before it,the list without its parentheses,where the list starts,and the rest.\010local splitBody=function(text:string):(string?,string,number,string)\010\009local start:number=string.find(text,\034%S\034) or #text+1\010\009local level:string?=string.match(text,\034^%-%-%[(=*)%[\034,start)\010\009if level then\010\009\009local open:number=start+#level+4\010\009\009local close:number?=string.find(text,\034]\034..level..\034]\034,open,true)\010\009\009if not close then return nil,\034\034,0,text end\010\009\009local listed:string?=string.match(string.sub(text,open,close-1),\034^%s*%(%s*(<.*)%)%s*$\034)\010\009\009if not listed then return nil,\034\034,0,text end\010\009\009return string.sub(text,1,start-1),listed,(string.find(text,\034<\034,open,true)::number),string.sub(text,close+#level+2)\010\009end\010\009local newline:number=string.find(text,\034\092n\034,start,true) or #text+1\010\009local line:string=string.gsub(string.sub(text,start,newline-1),\034%s+$\034,\034\034)\010\009local dashes:string=string.match(line,\034^%-*%s*\034) or \034\034\010\009local body:string=string.sub(line,#dashes+1)\010\009local inner:string?=string.match(body,\034^%(%s*(<.*)%)$\034)\010\009if not inner then return nil,\034\034,0,text end\010\009local listFirst:number=start+#dashes+(string.find(body,\034<\034,1,true)::number)-1\010\009return string.sub(text,1,start-1),inner,listFirst,string.sub(text,newline)\010end\010return function(value:string?,...):(string?,{any}?)\010\009local headers,local_headers,global_functions,local_functions,env,returns,ast,index,script,arguments=...\010\009local live:boolean=ast~=nil and buffer.readu8(ast,index)==11\010\009local rows:{any}={}\010\009local list:string,listFirst:number,rest:string=\034\034,1,\034\034\010\009--What a region keeps in front of the code,exactly as written.\010\009local kept:string=\034\034\010\009if live and arguments then\010\009\009list,rest=arguments,value or \034\034\010\009elseif live then\010\009\009local before:string?,inner:string,at:number,after:string=splitBody(value or \034\034)\010\009\009local message:string?=nil\010\009\009if not before then message=\034Write the list after <Combine>:--[=[(<a>,<b>)]=] or --(<a>,<b>)\034 end\010\009\009if message then\010\009\009\009if returns then error(message,0) end\010\009\009\009return nil,{{1,math.max(1,#(value or \034\034)),Enum.Severity.Error,message}}\010\009\009end\010\009\009list,listFirst,rest=inner,at,after\010\009\009--The list is Combine's own:it stays in the file as a comment and no entry sees it.Written on the\010\009\009--directive line,Include moves it to the next one,so it has to become a comment there.\010\009\009local line:string=string.sub(value::string,#before+1,#(value::string)-#after)\010\009\009kept=before..(if string.find(line,\034^%-%-\034) then line else \034--\034..line)\010\009elseif value then\010\009\009list=value\010\009\009--A list wrapped in one pair of parentheses is the same list.\010\009\009local inner:string?=string.match(list,\034^%s*%(%s*(<.*)%)%s*$\034)\010\009\009if inner then listFirst=string.find(list,\034<\034,1,true)::number;list=inner end\010\009end\010\009local stages,problem=parseList(list)\010\009if problem then\010\009\009if returns then error(problem[3],0) end\010\009\009table.insert(rows,{listFirst+problem[1]-1,listFirst+problem[2]-1,Enum.Severity.Error,problem[3]})\010\009end\010\010\009local result:string?=if live then rest else nil\010\009for _,stage in stages do\010\009\009local nameFirst:number,nameLast:number=listFirst+stage.first-1,listFirst+stage.last-1\010\009\009local run=local_functions and local_functions[stage.name] or global_functions and global_functions[stage.name]\010\009\009if not run then\010\009\009\009local message:string=\034No macro <\034..stage.name..\034>\034\010\009\009\009if returns then error(message,0) end\010\009\009\009table.insert(rows,{nameFirst,nameLast,Enum.Severity.Error,message})\010\009\009\009continue\010\009\009end\010\009\009local own:string?=if stage.args and string.find(stage.args,\034%S\034) then stage.args else nil\010\009\009--With nothing before it,a stage sees what it would see on its own:nil or \034\034.\010\009\009local input:string?\010\009\009if live then input=result else input=own or result or stage.args end\010\009\009local success:boolean,output:any,lint:any=pcall(run,input,headers,local_headers,global_functions,local_functions,env,returns,ast,index,script,stage.args)\010\009\009if not success then\010\009\009\009if returns then error(output,0) end\010\009\009\009table.insert(rows,{nameFirst,nameLast,Enum.Severity.Error,tostring(output)})\010\009\009\009continue\010\009\009end\010\009\009if lint then\010\009\009\009--Where the stage's input sits in ours.Generated text has no place,so those rows go on the name.\010\009\009\009local shift:number?=if live then #(value or \034\034)-#rest elseif own then listFirst+stage.argsFirst-2 else nil\010\009\009\009for _,row in lint do\010\009\009\009\009if shift then\010\009\009\009\009\009table.insert(rows,{row[1]+shift,row[2]+shift,row[3],row[4]})\010\009\009\009\009else\010\009\009\009\009\009table.insert(rows,{nameFirst,nameLast,row[3],row[4]})\010\009\009\009\009end\010\009\009\009end\010\009\009end\010\009\009--While analysing,every stage lints the text as written.\010\009\009if returns and output~=nil then\010\009\009\009result=if not live and own and result then result..\034\092n\034..output else output\010\009\009end\010\009end\010\010\009local lint:{any}?=if #rows>0 then rows else nil\010\009if not returns then return nil,lint end\010\009if not live then return result,lint end\010\009local body:string=result or rest\010\009--Only a line comment needs the break:a long one can share its line with the code.\010\009if kept~=\034\034 and not string.find(kept,\034%-%-%[=*%[\034) and not string.find(body,\034^[\092r\092n]\034) then body=\034\092n\034..body end\010\009return kept..body,lint\010end\010"..
			"\194`\008\000\000\013PublishHeader--!strict\010--!optimize 2\010--Names written as A,B or <A>,<B<C>>.\010local parseNames=function(text:string):{{any}}\010\009local names:{{any}}={}\010\009local position:number=1\010\009while true do\010\009\009position=string.find(text,\034[^%s,]\034,position) or #text+1\010\009\009if position>#text then return names end\010\009\009if string.sub(text,position,position)==\034<\034 then\010\009\009\009local first:number,last:number?=string.find(text,\034%b<>\034,position)\010\009\009\009if first~=position or not last then\010\009\009\009\009table.insert(names,{string.sub(text,position),position,#text})\010\009\009\009\009return names\010\009\009\009end\010\009\009\009table.insert(names,{string.sub(text,position+1,(last::number)-1),position,last})\010\009\009\009position=(last::number)+1\010\009\009else\010\009\009\009local last:number=(string.find(text,\034,\034,position,true) or #text+1)-1\010\009\009\009table.insert(names,{(string.gsub(string.sub(text,position,last),\034%s+$\034,\034\034)),position,last})\010\009\009\009position=last+1\010\009\009end\010\009end\010end\010\010local findFolded=function(map:{[string]:string},name:string):string?\010\009local wanted:string=string.lower(name)\010\009for key,text in map do\010\009\009if string.lower(key)==wanted then return text end\010\009end\010\009return nil\010end\010\010--Every --#def... in a script,wrapped the way Include wraps a local definition.\010return function(value:string?,...):(string?,{any}?)\010\009local _,local_headers,_,_,_,returns=...\010\009local Include=(_G::any).Include\010\009local names=parseNames(value or \034\034)\010\009local rows:{any}={}\010\009local changed:{string}={}\010\009for _,entry in names do\010\009\009local name:string,first:number,last:number=entry[1],entry[2],entry[3]\010\009\009local source=findFolded(local_headers or {},name)\010\009\009local problem:string?=nil\010\009\009if not source then\010\009\009\009problem=\034No local header \034..name\010\009\009end\010\009\009if problem then\010\009\009\009if returns then error(problem,0) end\010\009\009\009table.insert(rows,{first,last,Enum.Severity.Error,problem})\010\009\009elseif Include.GetHeader(name)~=source then\010\009\009\009if returns then\010\009\009\009\009Include.RegisterHeader(name,source)\010\009\009\009\009table.insert(changed,name)\010\009\009\009else\010\009\009\009\009table.insert(rows,{first,last,Enum.Severity.Information,\034Sync to publish \034..name})\010\009\009\009end\010\009\009end\010\009end\010\009if #changed>0 then\010\009\009Include.Save()\010\009\009print(\034[PublishHeader] published \034..table.concat(changed,\034, \034))\010\009end\010\009return if returns then \034\034 else nil,if #rows>0 then rows else nil\010end\010"..
			"\194\161\016\000\000\012PublishMacro--!strict\010--!optimize 2\010--Names written as A,B or <A>,<B<C>>.\010local parseNames=function(text:string):{{any}}\010\009local names:{{any}}={}\010\009local position:number=1\010\009while true do\010\009\009position=string.find(text,\034[^%s,]\034,position) or #text+1\010\009\009if position>#text then return names end\010\009\009if string.sub(text,position,position)==\034<\034 then\010\009\009\009local first:number,last:number?=string.find(text,\034%b<>\034,position)\010\009\009\009if first~=position or not last then\010\009\009\009\009table.insert(names,{string.sub(text,position),position,#text})\010\009\009\009\009return names\010\009\009\009end\010\009\009\009table.insert(names,{string.sub(text,position+1,(last::number)-1),position,last})\010\009\009\009position=(last::number)+1\010\009\009else\010\009\009\009local last:number=(string.find(text,\034,\034,position,true) or #text+1)-1\010\009\009\009table.insert(names,{(string.gsub(string.sub(text,position,last),\034%s+$\034,\034\034)),position,last})\010\009\009\009position=last+1\010\009\009end\010\009end\010end\010\010local findFolded=function(map:{[string]:string},name:string):string?\010\009local wanted:string=string.lower(name)\010\009for key,text in map do\010\009\009if string.lower(key)==wanted then return text end\010\009end\010\009return nil\010end\010\010--Every --#def... in a script,wrapped the way Include wraps a local definition.\010local definitions=function(source:string,directives:{[string]:boolean}):{[string]:string}\010\009local found:{[string]:string}={}\010\009local position:number=1\010\009while true do\010\009\009local start:number?,finish:number?,word:string?=string.find(source,\034%-%-#(def[%a_]*)\034,position)\010\009\009if not start then return found end\010\009\009position=(finish::number)+1\010\009\009local lineStart:number=start\010\009\009while lineStart>1 and string.sub(source,lineStart-1,lineStart-1)~=\034\092n\034 do lineStart-=1 end\010\009\009--Only a directive that opens its line.\010\009\009if not directives[word::string] or string.find(string.sub(source,lineStart,start-1),\034%S\034) then continue end\010\009\009local open:number,close:number?=string.find(source,\034^[ \092t]*%b<>\034,position)\010\009\009if not close then continue end\010\009\009local name:string=string.sub(source,(string.find(source,\034<\034,open,true)::number)+1,close-1)\010\009\009local parameterFirst:number?,parameterLast:number?=string.find(source,\034^[ \092t]*%b()\034,close+1)\010\009\009if not parameterLast then continue end\010\009\009local parameters:string=string.sub(source,(string.find(source,\034(\034,parameterFirst::number,true)::number)+1,parameterLast-1)\010\009\009local _,bodyOpen,level=string.find(source,\034^%s*%-%-%[(=*)%[\034,parameterLast+1)\010\009\009if not bodyOpen then continue end\010\009\009local bodyClose:number?,bodyEnd:number?=string.find(source,\034]\034..(level::string)..\034]\034,bodyOpen+1,true)\010\009\009if not bodyClose then continue end\010\009\009found[name]=\034return function(\034..parameters..\034)\092n\034..string.sub(source,bodyOpen+1,bodyClose-1)..\034\092nend\034\010\009\009position=(bodyEnd::number)+1\010\009end\010end\010\010return function(value:string?,...):(string?,{any}?)\010\009local _,local_headers,_,_,_,returns,_,_,script=...\010\009local Include=(_G::any).Include\010\009local names=parseNames(value or \034\034)\010\009local rows:{any}={}\010\009local directives:{[string]:boolean}={def=true,def_func=true}\010\009local locals:{[string]:string}?=nil\010\009if script and #names>0 then\010\009\009local source=game:GetService(\034ScriptEditorService\034):GetEditorSource(script)\010\009\009locals=definitions(source,directives)\010\009end\010\009local changed:{string}={}\010\009for _,entry in names do\010\009\009local name:string,first:number,last:number=entry[1],entry[2],entry[3]\010\009\009--A local definition first,then a local header holding the module source (--#copy works).\010\009\009local source:string?=locals and findFolded(locals,name)\010\009\009if source then\010\009\009\009source=\034--!optimize 2\092n\034..source\010\009\009else\010\009\009\009source=findFolded(local_headers or {},name)\010\009\009end\010\009\009local problem:string?=nil\010\009\009if not source then\010\009\009\009problem=\034No local macro \034..name\010\009\009elseif next(directives) then\010\009\009\009local chunk,failure=loadstring(source,name)\010\009\009\009if not chunk then problem=name..\034 does not compile: \034..tostring(failure) end\010\009\009end\010\009\009if problem then\010\009\009\009if returns then error(problem,0) end\010\009\009\009table.insert(rows,{first,last,Enum.Severity.Error,problem})\010\009\009elseif Include.GetMacroFunction(name)~=source then\010\009\009\009if returns then\010\009\009\009\009Include.RegisterMacroFunction(name,source)\010\009\009\009\009table.insert(changed,name)\010\009\009\009else\010\009\009\009\009table.insert(rows,{first,last,Enum.Severity.Information,\034Sync to publish \034..name})\010\009\009\009end\010\009\009end\010\009end\010\009if #changed>0 then\010\009\009Include.Save()\010\009\009print(\034[PublishMacro] published \034..table.concat(changed,\034, \034))\010\009end\010\009return if returns then \034\034 else nil,if #rows>0 then rows else nil\010end\010"..
			"\194\172\016\000\000\016PublishCompleter--!strict\010--!optimize 2\010--Names written as A,B or <A>,<B<C>>.\010local parseNames=function(text:string):{{any}}\010\009local names:{{any}}={}\010\009local position:number=1\010\009while true do\010\009\009position=string.find(text,\034[^%s,]\034,position) or #text+1\010\009\009if position>#text then return names end\010\009\009if string.sub(text,position,position)==\034<\034 then\010\009\009\009local first:number,last:number?=string.find(text,\034%b<>\034,position)\010\009\009\009if first~=position or not last then\010\009\009\009\009table.insert(names,{string.sub(text,position),position,#text})\010\009\009\009\009return names\010\009\009\009end\010\009\009\009table.insert(names,{string.sub(text,position+1,(last::number)-1),position,last})\010\009\009\009position=(last::number)+1\010\009\009else\010\009\009\009local last:number=(string.find(text,\034,\034,position,true) or #text+1)-1\010\009\009\009table.insert(names,{(string.gsub(string.sub(text,position,last),\034%s+$\034,\034\034)),position,last})\010\009\009\009position=last+1\010\009\009end\010\009end\010end\010\010local findFolded=function(map:{[string]:string},name:string):string?\010\009local wanted:string=string.lower(name)\010\009for key,text in map do\010\009\009if string.lower(key)==wanted then return text end\010\009end\010\009return nil\010end\010\010--Every --#def... in a script,wrapped the way Include wraps a local definition.\010local definitions=function(source:string,directives:{[string]:boolean}):{[string]:string}\010\009local found:{[string]:string}={}\010\009local position:number=1\010\009while true do\010\009\009local start:number?,finish:number?,word:string?=string.find(source,\034%-%-#(def[%a_]*)\034,position)\010\009\009if not start then return found end\010\009\009position=(finish::number)+1\010\009\009local lineStart:number=start\010\009\009while lineStart>1 and string.sub(source,lineStart-1,lineStart-1)~=\034\092n\034 do lineStart-=1 end\010\009\009--Only a directive that opens its line.\010\009\009if not directives[word::string] or string.find(string.sub(source,lineStart,start-1),\034%S\034) then continue end\010\009\009local open:number,close:number?=string.find(source,\034^[ \092t]*%b<>\034,position)\010\009\009if not close then continue end\010\009\009local name:string=string.sub(source,(string.find(source,\034<\034,open,true)::number)+1,close-1)\010\009\009local parameterFirst:number?,parameterLast:number?=string.find(source,\034^[ \092t]*%b()\034,close+1)\010\009\009if not parameterLast then continue end\010\009\009local parameters:string=string.sub(source,(string.find(source,\034(\034,parameterFirst::number,true)::number)+1,parameterLast-1)\010\009\009local _,bodyOpen,level=string.find(source,\034^%s*%-%-%[(=*)%[\034,parameterLast+1)\010\009\009if not bodyOpen then continue end\010\009\009local bodyClose:number?,bodyEnd:number?=string.find(source,\034]\034..(level::string)..\034]\034,bodyOpen+1,true)\010\009\009if not bodyClose then continue end\010\009\009found[name]=\034return function(\034..parameters..\034)\092n\034..string.sub(source,bodyOpen+1,bodyClose-1)..\034\092nend\034\010\009\009position=(bodyEnd::number)+1\010\009end\010end\010\010return function(value:string?,...):(string?,{any}?)\010\009local _,local_headers,_,_,_,returns,_,_,script=...\010\009local Include=(_G::any).Include\010\009local names=parseNames(value or \034\034)\010\009local rows:{any}={}\010\009local directives:{[string]:boolean}={def_autocomplete=true}\010\009local locals:{[string]:string}?=nil\010\009if script and #names>0 then\010\009\009local source=game:GetService(\034ScriptEditorService\034):GetEditorSource(script)\010\009\009locals=definitions(source,directives)\010\009end\010\009local changed:{string}={}\010\009for _,entry in names do\010\009\009local name:string,first:number,last:number=entry[1],entry[2],entry[3]\010\009\009--A local definition first,then a local header holding the module source (--#copy works).\010\009\009local source:string?=locals and findFolded(locals,name)\010\009\009if source then\010\009\009\009source=\034--!optimize 2\092n\034..source\010\009\009else\010\009\009\009source=findFolded(local_headers or {},name)\010\009\009end\010\009\009local problem:string?=nil\010\009\009if not source then\010\009\009\009problem=\034No local completer \034..name\010\009\009elseif next(directives) then\010\009\009\009local chunk,failure=loadstring(source,name)\010\009\009\009if not chunk then problem=name..\034 does not compile: \034..tostring(failure) end\010\009\009end\010\009\009if problem then\010\009\009\009if returns then error(problem,0) end\010\009\009\009table.insert(rows,{first,last,Enum.Severity.Error,problem})\010\009\009elseif Include.GetAutoCompleter(name)~=source then\010\009\009\009if returns then\010\009\009\009\009Include.RegisterAutoCompleter(name,source)\010\009\009\009\009table.insert(changed,name)\010\009\009\009else\010\009\009\009\009table.insert(rows,{first,last,Enum.Severity.Information,\034Sync to publish \034..name})\010\009\009\009end\010\009\009end\010\009end\010\009if #changed>0 then\010\009\009Include.Save()\010\009\009print(\034[PublishCompleter] published \034..table.concat(changed,\034, \034))\010\009end\010\009return if returns then \034\034 else nil,if #rows>0 then rows else nil\010end\010"..
			"\194\143\016\000\000\013PublishLinter--!strict\010--!optimize 2\010--Names written as A,B or <A>,<B<C>>.\010local parseNames=function(text:string):{{any}}\010\009local names:{{any}}={}\010\009local position:number=1\010\009while true do\010\009\009position=string.find(text,\034[^%s,]\034,position) or #text+1\010\009\009if position>#text then return names end\010\009\009if string.sub(text,position,position)==\034<\034 then\010\009\009\009local first:number,last:number?=string.find(text,\034%b<>\034,position)\010\009\009\009if first~=position or not last then\010\009\009\009\009table.insert(names,{string.sub(text,position),position,#text})\010\009\009\009\009return names\010\009\009\009end\010\009\009\009table.insert(names,{string.sub(text,position+1,(last::number)-1),position,last})\010\009\009\009position=(last::number)+1\010\009\009else\010\009\009\009local last:number=(string.find(text,\034,\034,position,true) or #text+1)-1\010\009\009\009table.insert(names,{(string.gsub(string.sub(text,position,last),\034%s+$\034,\034\034)),position,last})\010\009\009\009position=last+1\010\009\009end\010\009end\010end\010\010local findFolded=function(map:{[string]:string},name:string):string?\010\009local wanted:string=string.lower(name)\010\009for key,text in map do\010\009\009if string.lower(key)==wanted then return text end\010\009end\010\009return nil\010end\010\010--Every --#def... in a script,wrapped the way Include wraps a local definition.\010local definitions=function(source:string,directives:{[string]:boolean}):{[string]:string}\010\009local found:{[string]:string}={}\010\009local position:number=1\010\009while true do\010\009\009local start:number?,finish:number?,word:string?=string.find(source,\034%-%-#(def[%a_]*)\034,position)\010\009\009if not start then return found end\010\009\009position=(finish::number)+1\010\009\009local lineStart:number=start\010\009\009while lineStart>1 and string.sub(source,lineStart-1,lineStart-1)~=\034\092n\034 do lineStart-=1 end\010\009\009--Only a directive that opens its line.\010\009\009if not directives[word::string] or string.find(string.sub(source,lineStart,start-1),\034%S\034) then continue end\010\009\009local open:number,close:number?=string.find(source,\034^[ \092t]*%b<>\034,position)\010\009\009if not close then continue end\010\009\009local name:string=string.sub(source,(string.find(source,\034<\034,open,true)::number)+1,close-1)\010\009\009local parameterFirst:number?,parameterLast:number?=string.find(source,\034^[ \092t]*%b()\034,close+1)\010\009\009if not parameterLast then continue end\010\009\009local parameters:string=string.sub(source,(string.find(source,\034(\034,parameterFirst::number,true)::number)+1,parameterLast-1)\010\009\009local _,bodyOpen,level=string.find(source,\034^%s*%-%-%[(=*)%[\034,parameterLast+1)\010\009\009if not bodyOpen then continue end\010\009\009local bodyClose:number?,bodyEnd:number?=string.find(source,\034]\034..(level::string)..\034]\034,bodyOpen+1,true)\010\009\009if not bodyClose then continue end\010\009\009found[name]=\034return function(\034..parameters..\034)\092n\034..string.sub(source,bodyOpen+1,bodyClose-1)..\034\092nend\034\010\009\009position=(bodyEnd::number)+1\010\009end\010end\010\010return function(value:string?,...):(string?,{any}?)\010\009local _,local_headers,_,_,_,returns,_,_,script=...\010\009local Include=(_G::any).Include\010\009local names=parseNames(value or \034\034)\010\009local rows:{any}={}\010\009local directives:{[string]:boolean}={def_linter=true}\010\009local locals:{[string]:string}?=nil\010\009if script and #names>0 then\010\009\009local source=game:GetService(\034ScriptEditorService\034):GetEditorSource(script)\010\009\009locals=definitions(source,directives)\010\009end\010\009local changed:{string}={}\010\009for _,entry in names do\010\009\009local name:string,first:number,last:number=entry[1],entry[2],entry[3]\010\009\009--A local definition first,then a local header holding the module source (--#copy works).\010\009\009local source:string?=locals and findFolded(locals,name)\010\009\009if source then\010\009\009\009source=\034--!optimize 2\092n\034..source\010\009\009else\010\009\009\009source=findFolded(local_headers or {},name)\010\009\009end\010\009\009local problem:string?=nil\010\009\009if not source then\010\009\009\009problem=\034No local linter \034..name\010\009\009elseif next(directives) then\010\009\009\009local chunk,failure=loadstring(source,name)\010\009\009\009if not chunk then problem=name..\034 does not compile: \034..tostring(failure) end\010\009\009end\010\009\009if problem then\010\009\009\009if returns then error(problem,0) end\010\009\009\009table.insert(rows,{first,last,Enum.Severity.Error,problem})\010\009\009elseif Include.GetLinter(name)~=source then\010\009\009\009if returns then\010\009\009\009\009Include.RegisterLinter(name,source)\010\009\009\009\009table.insert(changed,name)\010\009\009\009else\010\009\009\009\009table.insert(rows,{first,last,Enum.Severity.Information,\034Sync to publish \034..name})\010\009\009\009end\010\009\009end\010\009end\010\009if #changed>0 then\010\009\009Include.Save()\010\009\009print(\034[PublishLinter] published \034..table.concat(changed,\034, \034))\010\009end\010\009return if returns then \034\034 else nil,if #rows>0 then rows else nil\010end\010"..
			"\195\155*\000\000\010use_struct--!strict\010--!optimize 2\010type Field={name:string,kind:string,nocast:boolean,optional:boolean,index:number,first:number,last:number}\010type Struct={fields:{Field},byName:{[string]:Field}}\010type Token={kind:string,text:string,first:number,last:number,line:number}\010\010--Each line is \034Type Name\034 or \034[n] Type Name\034.[n] claims that key whatever the order;the others take the\010--free keys from 1 in the order written.\034NOCAST\034 in front means no cast is added for that field.\010--\034?\034 in front means a { } may leave the field out,whatever its type.\010--Returns the struct and lint rows.\010local parseStruct=function(text:string):(Struct,{any})\010\009local struct:Struct={fields={},byName={}}\010\009local rows:{any}={}\010\009local claimed:{[number]:Field}={}\010\009local ordered:{Field}={}\010\009local position:number=1\010\009while position<=#text do\010\009\009local newline:number=string.find(text,\034\092n\034,position,true) or #text+1\010\009\009local line:string=string.sub(text,position,newline-1)\010\009\009local body:string=string.gsub(string.gsub(line,\034%-%-.*$\034,\034\034),\034%s+$\034,\034\034)\010\009\009local lead:number=#(string.match(body,\034^%s*\034) or \034\034)\010\009\009local first:number,last:number=position+lead,position+#body-1\010\009\009position=newline+1\010\009\009body=string.sub(body,lead+1)\010\009\009if body==\034\034 then continue end\010\009\009--The tags NOCAST and ? and the claim [n] may come in any order.\010\009\009local typed:string=body\010\009\009local claim:string?=nil\010\009\009local nocast:boolean,optional:boolean=false,false\010\009\009while true do\010\009\009\009local uncast:string?=string.match(typed,\034^NOCAST%s+(.*)$\034)\010\009\009\009if uncast then nocast,typed=true,uncast continue end\010\009\009\009local loose:string?=string.match(typed,\034^%?%s*(.*)$\034)\010\009\009\009if loose then optional,typed=true,loose continue end\010\009\009\009local number:string?,rest:string=string.match(typed,\034^%[(%d+)%]%s*(.*)$\034)\010\009\009\009if number and not claim then claim,typed=number,rest continue end\010\009\009\009break\010\009\009end\010\009\009local kind:string?,name:string?=string.match(typed,\034^(.-)%s+([%a_][%w_]*)$\034)\010\009\009if not kind or not name or kind==\034\034 then\010\009\009\009table.insert(rows,{first,last,Enum.Severity.Error,\034Write a field as: Type Name, or [n] Type Name\034})\010\009\009\009continue\010\009\009end\010\009\009if struct.byName[name] then\010\009\009\009table.insert(rows,{first,last,Enum.Severity.Error,\034Field \034..name..\034 is declared twice\034})\010\009\009\009continue\010\009\009end\010\009\009local field:Field={name=name,kind=kind,nocast=nocast,optional=optional,index=0,first=first,last=last}\010\009\009struct.byName[name]=field\010\009\009table.insert(struct.fields,field)\010\009\009local wanted:number?=tonumber(claim)\010\009\009if wanted and wanted<1 then\010\009\009\009table.insert(rows,{first,last,Enum.Severity.Error,\034Keys start at 1\034})\010\009\009\009table.insert(ordered,field)\010\009\009elseif wanted and claimed[wanted] then\010\009\009\009table.insert(rows,{first,last,Enum.Severity.Warning,\034[\034..wanted..\034] is already claimed by \034..claimed[wanted].name})\010\009\009\009table.insert(ordered,field)\010\009\009elseif wanted then\010\009\009\009field.index=wanted\010\009\009\009claimed[wanted]=field\010\009\009else\010\009\009\009table.insert(ordered,field)\010\009\009end\010\009end\010\009local free:number=1\010\009for _,field in ordered do\010\009\009while claimed[free] do free+=1 end\010\009\009field.index=free\010\009\009claimed[free]=field\010\009end\010\009return struct,rows\010end\010\010local SYMBOLS:{string}={\034...\034,\034..=\034,\034//=\034,\034::\034,\034==\034,\034~=\034,\034<=\034,\034>=\034,\034..\034,\034//\034,\034+=\034,\034-=\034,\034*=\034,\034/=\034,\034%=\034,\034^=\034,\034->\034}\010--Comments are tokens,so a field anchor can be found;blanks are not.\010local lex=function(text:string):{Token}\010\009local tokens:{Token}={}\010\009local position:number,line:number=1,1\010\009local longEnd=function(open:number):number?\010\009\009local level:string?=string.match(text,\034^%[(=*)%[\034,open)\010\009\009if not level then return nil end\010\009\009local _,finish=string.find(text,\034]\034..level..\034]\034,open+#level+2,true)\010\009\009return finish or #text\010\009end\010\009while position<=#text do\010\009\009local char:string=string.sub(text,position,position)\010\009\009if string.match(char,\034%s\034) then\010\009\009\009if char==\034\092n\034 then line+=1 end\010\009\009\009position+=1\010\009\009\009continue\010\009\009end\010\009\009local kind:string,last:number=\034symbol\034,position\010\009\009if string.sub(text,position,position+1)==\034--\034 then\010\009\009\009kind=\034comment\034\010\009\009\009last=longEnd(position+2) or ((string.find(text,\034\092n\034,position,true) or #text+1)-1)\010\009\009elseif char==\034\092\034\034 or char==\034'\034 or char==\034`\034 then\010\009\009\009kind=\034string\034\010\009\009\009local scan:number=position+1\010\009\009\009while scan<=#text do\010\009\009\009\009local found:string=string.sub(text,scan,scan)\010\009\009\009\009if found==\034\092\092\034 then scan+=2 continue end\010\009\009\009\009if found==char or found==\034\092n\034 and char~=\034`\034 then break end\010\009\009\009\009scan+=1\010\009\009\009end\010\009\009\009last=math.min(scan,#text)\010\009\009elseif char==\034[\034 and longEnd(position) then\010\009\009\009kind=\034string\034\010\009\009\009last=longEnd(position)::number\010\009\009elseif string.match(char,\034[%a_]\034) then\010\009\009\009kind=\034name\034\010\009\009\009local _,finish=string.find(text,\034^[%w_]+\034,position)\010\009\009\009last=finish::number\010\009\009elseif string.match(char,\034%d\034) or char==\034.\034 and string.match(text,\034^%.%d\034,position) then\010\009\009\009kind=\034number\034\010\009\009\009local _,finish=string.find(text,\034^[%w_%.]+\034,position)\010\009\009\009last=finish::number\010\009\009else\010\009\009\009for _,symbol in SYMBOLS do\010\009\009\009\009if string.sub(text,position,position+#symbol-1)==symbol then last=position+#symbol-1 break end\010\009\009\009end\010\009\009end\010\009\009local word:string=string.sub(text,position,last)\010\009\009table.insert(tokens,{kind=kind,text=word,first=position,last=last,line=line})\010\009\009for _ in string.gmatch(word,\034\092n\034) do line+=1 end\010\009\009position=last+1\010\009end\010\009return tokens\010end\010\010local anchorName=function(token:Token?):string?\010\009return if token and token.kind==\034comment\034 then string.match(token.text,\034^%-%-%[%[%s*([%a_][%w_]*)%s*%]%]$\034) else nil\010end\010local nextCode=function(tokens:{Token},index:number):number\010\009index+=1\010\009while tokens[index] and tokens[index].kind==\034comment\034 do index+=1 end\010\009return index\010end\010--An \034if\034 after one of these is an expression,which has no \034end\034.\010local BEFORE_EXPRESSION:{[string]:boolean}={[\034=\034]=true,[\034(\034]=true,[\034,\034]=true,[\034{\034]=true,[\034[\034]=true,[\034return\034]=true,[\034and\034]=true,[\034or\034]=true,[\034not\034]=true,[\034..\034]=true,[\034+\034]=true,[\034-\034]=true,[\034*\034]=true,[\034/\034]=true,[\034==\034]=true,[\034~=\034]=true,[\034<\034]=true,[\034>\034]=true,[\034<=\034]=true,[\034>=\034]=true}\010--The first token of each entry of the constructor opened at open,and where it closes if it does.\010local entries=function(tokens:{Token},open:number):({number},number?)\010\009local starts:{number}={}\010\009local depth:number,blocks:number=1,0\010\009local previous:string,fresh:boolean=\034{\034,true\010\009local index:number=nextCode(tokens,open)\010\009while tokens[index] do\010\009\009local word:string=tokens[index].text\010\009\009if fresh and word~=\034}\034 then table.insert(starts,index) end\010\009\009fresh=false\010\009\009if word==\034function\034 then blocks+=1\010\009\009elseif blocks>0 and (word==\034do\034 or word==\034if\034 and not BEFORE_EXPRESSION[previous]) then blocks+=1\010\009\009elseif blocks>0 and word==\034end\034 then blocks-=1\010\009\009elseif word==\034{\034 or word==\034(\034 or word==\034[\034 then depth+=1\010\009\009elseif word==\034}\034 or word==\034)\034 or word==\034]\034 then\010\009\009\009depth-=1\010\009\009\009if depth==0 then return starts,index end\010\009\009elseif (word==\034,\034 or word==\034;\034) and depth==1 and blocks==0 then fresh=true end\010\009\009previous=word\010\009\009index=nextCode(tokens,index)\010\009end\010\009return starts,nil\010end\010--The \034{\034 given to the variable named at index on its own line,if any.\010local constructorAt=function(tokens:{Token},index:number):number?\010\009local scan:number=index+1\010\009while tokens[scan] and tokens[scan].line==tokens[index].line do\010\009\009if tokens[scan].text==\034=\034 then\010\009\009\009local open:number=nextCode(tokens,scan)\010\009\009\009return if tokens[open] and tokens[open].text==\034{\034 then open else nil\010\009\009end\010\009\009scan+=1\010\009end\010\009return nil\010end\010local findHeader=function(name:string,first:{[string]:string}?,second:{[string]:string}?):string?\010\009local wanted:string=string.lower(name..\034_struct\034)\010\009for _,set in {first or {},second or {}} do\010\009\009for key,text in set do\010\009\009\009if string.lower(key)==wanted then return text end\010\009\009end\010\009end\010\009return nil\010end\010--Local struct headers come from the script being edited,others from the Include library.\010local headerText=function(name:string):string?\010\009local active=game:GetService(\034StudioService\034).ActiveScript\010\009if active then\010\009\009local source:string=game:GetService(\034ScriptEditorService\034):GetEditorSource(active)\010\009\009for title,level,body in string.gmatch(source,\034%-%-#header%s*<([%w_]+)>[^\092n]*\092n%s*%-%-%[(=*)%[(.-)%]%2%]\034) do\010\009\009\009if string.lower(title)==string.lower(name..\034_struct\034) then return body end\010\009\009end\010\009end\010\009local include=(_G::any).Include\010\009return if include then include.GetHeader(name..\034_struct\034) else nil\010end\010\010local structFor=function(name:string):Struct?\010\009local text:string?=headerText(name)\010\009return if text then (parseStruct(text)) else nil\010end\010local rowFor=function(start:number,finish:number,text:string,field:Field):{any}\010\009return {start,finish,text,field.name..\034: \034..field.kind..\034 [\034..field.index..\034]\034}\010end\010\010return function(_value:string?,written:string,position:number,_global:any,_local:any):{any}?\010\009local before:string=string.sub(written,1,position-1)\010\009local tokens:{Token}=lex(before)\010\009local bound:{[string]:string}={}\010\009local last:Token?=tokens[#tokens]\010\009if not last or last.last~=#before then\010\009\009--Nothing is offered on an empty spot,or accepting it would add text you did not ask for.\010\009\009return nil\010\009end\010\009--Which variables are marked,and whether the cursor sits on a key of one's constructor.\010\009for index,token in tokens do\010\009\009if token.kind~=\034name\034 or tokens[index-1] and (tokens[index-1].text==\034.\034 or tokens[index-1].text==\034:\034) then continue end\010\009\009local anchor:string?=anchorName(tokens[index+1])\010\009\009local colon:Token?=tokens[index+2]\010\009\009if anchor and (tokens[index-1] and tokens[index-1].text==\034local\034 or colon and colon.text==\034:\034) then bound[token.text]=anchor end\010\009\009local name:string?=bound[token.text]\010\009\009if not name then continue end\010\009\009local open:number?=constructorAt(tokens,index)\010\009\009if not open then continue end\010\009\009local starts,closed=entries(tokens,open)\010\009\009if closed or starts[#starts]~=#tokens or last.kind~=\034name\034 then continue end\010\009\009local struct:Struct?=structFor(name)\010\009\009if not struct then return nil end\010\009\009local used:{[string]:boolean}={}\010\009\009for _,at in starts do\010\009\009\009local marked:string?=anchorName(tokens[at-1])\010\009\009\009if marked then used[marked]=true elseif at~=#tokens then used[tokens[at].text]=true end\010\009\009end\010\009\009local rows:{any}={}\010\009\009for _,field in struct.fields do\010\009\009\009if not used[field.name] then\010\009\009\009\009table.insert(rows,rowFor(last.first,#before,\034--[[\034..field.name..\034]][\034..field.index..\034]=\034,field))\010\009\009\009end\010\009\009end\010\009\009return rows\010\009end\010\010\009local variable:string?,separator:string,partial:string=string.match(before,\034([%a_][%w_]*)([%.%[])([%w_]*)$\034)\010\009if not variable or not bound[variable] then return nil end\010\009local struct:Struct?=structFor(bound[variable])\010\009if not struct then return nil end\010\009local start:number=position-#partial-1\010\009local finish:number=position-1\010\009if separator==\034[\034 and string.sub(written,position,position)==\034]\034 then finish=position end\010\009--At the start of a line the access is probably assigned to,which takes no cast.Sync adds it to reads.\010\009local line:string=string.match(before,\034[^\092n]*$\034) or \034\034\010\009local target:boolean=string.match(line,\034^%s*[%a_][%w_]*[%.%[][%w_]*$\034)~=nil\010\009local rows:{any}={}\010\009for _,field in struct.fields do\010\009\009local cast:string=if target or field.nocast then \034\034 else \034::\034..field.kind\010\009\009--The label must not begin with \034.\034 or \034[\034:Studio drops such a row once a letter is typed.\010\009\009table.insert(rows,rowFor(start,finish,\034--[[\034..field.name..\034]][\034..field.index..\034]\034..cast,field))\010\009end\010\009return rows\010end\010"..
			"\195j\008\000\000\006struct--!strict\010--!optimize 2\010local TYPES:{string}={\034number\034,\034string\034,\034boolean\034,\034vector\034,\034buffer\034,\034thread\034,\034any\034,\034unknown\034,\034Vector2\034,\034Vector2int16\034,\034Vector3\034,\034Vector3int16\034,\034CFrame\034,\034Color3\034,\034ColorSequence\034,\034ColorSequenceKeypoint\034,\034BrickColor\034,\034UDim\034,\034UDim2\034,\034Rect\034,\034Region3\034,\034Region3int16\034,\034Ray\034,\034RaycastParams\034,\034RaycastResult\034,\034OverlapParams\034,\034PathWaypoint\034,\034Path2DControlPoint\034,\034NumberRange\034,\034NumberSequence\034,\034NumberSequenceKeypoint\034,\034TweenInfo\034,\034DateTime\034,\034Random\034,\034Font\034,\034Faces\034,\034Axes\034,\034PhysicalProperties\034,\034Enum\034,\034EnumItem\034,\034RBXScriptSignal\034,\034RBXScriptConnection\034,\034SharedTable\034,\034Secret\034,\034Content\034,\034CatalogSearchParams\034,\034DockWidgetPluginGuiInfo\034,\034FloatCurveKey\034,\034RotationCurveKey\034,\034Instance\034,\034Player\034,\034Model\034,\034BasePart\034,\034Part\034,\034MeshPart\034,\034Folder\034,\034Attachment\034,\034Camera\034,\034Humanoid\034,\034Animator\034,\034Animation\034,\034AnimationTrack\034,\034AnimationController\034,\034ControllerManager\034,\034Motor6D\034,\034Weld\034,\034WeldConstraint\034,\034Sound\034,\034Tool\034,\034ModuleScript\034,\034RemoteEvent\034,\034UnreliableRemoteEvent\034,\034EditableImage\034,\034EditableMesh\034,\034GuiObject\034,\034ScreenGui\034,\034Frame\034,\034TextLabel\034,\034InputAction\034,\034{number}\034,\034{string}\034,\034()->()\034}\010return function(_value:string?,written:string,position:number,_global:any,_local:any):{any}?\010\009local line:string=string.match(string.sub(written,1,position-1),\034[^\092n]*$\034) or \034\034\010\009--Only once something is typed:a blank line offering types inserts one you did not ask for.\010\009--Past the tags and the claim,in any order.\010\009local body:string=string.gsub(line,\034^%s*\034,\034\034)\010\009repeat\010\009\009local before:string=body\010\009\009body=string.gsub(body,\034^NOCAST%s+\034,\034\034)\010\009\009body=string.gsub(body,\034^%?%s*\034,\034\034)\010\009\009body=string.gsub(body,\034^%[%d+%]%s*\034,\034\034)\010\009until body==before\010\009local partial:string?=string.match(body,\034^([%w_{(]+)$\034)\010\009if not partial then return nil end\010\009local rows:{any}={}\010\009--NOCAST goes once,in front of the type.\010\009if not string.find(line,\034NOCAST%s\034) and string.sub(\034nocast\034,1,#partial)==string.lower(partial) then\010\009\009table.insert(rows,{position-#partial,position-1,\034NOCAST \034,\034NOCAST\034})\010\009end\010\009for _,kind in TYPES do\010\009\009if string.sub(string.lower(kind),1,#partial)==string.lower(partial) then\010\009\009\009table.insert(rows,{position-#partial,position-1,kind..\034 \034,kind})\010\009\009end\010\009end\010\009return rows\010end\010"..
			"\195\214\022\000\000\007Combine--!strict\010--!optimize 2\010type Stage={name:string,args:string?,first:number,last:number,argsFirst:number}\010\010--The close that matches the open at \034from\034,skipping quoted strings.\010local matching=function(text:string,from:number,open:string,close:string):number?\010\009local depth:number,position:number=0,from\010\009while position<=#text do\010\009\009local char:string=string.sub(text,position,position)\010\009\009if char==\034\092\034\034 or char==\034'\034 or char==\034`\034 then\010\009\009\009position+=1\010\009\009\009while position<=#text do\010\009\009\009\009local inner:string=string.sub(text,position,position)\010\009\009\009\009if inner==\034\092\092\034 then position+=1 elseif inner==char then break end\010\009\009\009\009position+=1\010\009\009\009end\010\009\009elseif char==open then\010\009\009\009depth+=1\010\009\009elseif char==close and not (close==\034>\034 and string.sub(text,position-1,position-1)==\034-\034) then\010\009\009\009depth-=1\010\009\009\009if depth==0 then return position end\010\009\009end\010\009\009position+=1\010\009end\010\009return nil\010end\010\010--Returns the stages,then the first problem as {first,last,message}.\010local parseList=function(text:string):({Stage},{any}?)\010\009local stages:{Stage}={}\010\009local position:number=1\010\009while true do\010\009\009position=string.find(text,\034[^%s,]\034,position) or #text+1\010\009\009if position>#text then return stages,nil end\010\009\009if string.sub(text,position,position)~=\034<\034 then return stages,{position,#text,\034Expected <Name>\034} end\010\009\009local close:number?=matching(text,position,\034<\034,\034>\034)\010\009\009if not close then return stages,{position,#text,\034Missing >\034} end\010\009\009local stage:Stage={name=string.sub(text,position+1,close-1),args=nil,first=position,last=close,argsFirst=close+1}\010\009\009position=string.find(text,\034%S\034,close+1) or #text+1\010\009\009if string.sub(text,position,position)==\034(\034 then\010\009\009\009local finish:number?=matching(text,position,\034(\034,\034)\034)\010\009\009\009stage.argsFirst=position+1\010\009\009\009--An unfinished list still completes inside its parentheses.\010\009\009\009stage.args=string.sub(text,position+1,(finish or #text+1)-1)\010\009\009\009table.insert(stages,stage)\010\009\009\009if not finish then return stages,{position,#text,\034Missing )\034} end\010\009\009\009position=finish+1\010\009\009else\010\009\009\009table.insert(stages,stage)\010\009\009end\010\009\009position=string.find(text,\034%S\034,position) or #text+1\010\009\009if position<=#text and string.sub(text,position,position)~=\034,\034 then\010\009\009\009return stages,{position,#text,\034Expected , between entries\034}\010\009\009end\010\009end\010end\010\010--Splits a region or header body that starts with (<a>,<b>) in a long comment of any level,or on a line\010--as --(<a>,<b>) or bare.\010--Returns what comes before it,the list without its parentheses,where the list starts,and the rest.\010local splitBody=function(text:string):(string?,string,number,string)\010\009local start:number=string.find(text,\034%S\034) or #text+1\010\009local level:string?=string.match(text,\034^%-%-%[(=*)%[\034,start)\010\009if level then\010\009\009local open:number=start+#level+4\010\009\009local close:number?=string.find(text,\034]\034..level..\034]\034,open,true)\010\009\009if not close then return nil,\034\034,0,text end\010\009\009local listed:string?=string.match(string.sub(text,open,close-1),\034^%s*%(%s*(<.*)%)%s*$\034)\010\009\009if not listed then return nil,\034\034,0,text end\010\009\009return string.sub(text,1,start-1),listed,(string.find(text,\034<\034,open,true)::number),string.sub(text,close+#level+2)\010\009end\010\009local newline:number=string.find(text,\034\092n\034,start,true) or #text+1\010\009local line:string=string.gsub(string.sub(text,start,newline-1),\034%s+$\034,\034\034)\010\009local dashes:string=string.match(line,\034^%-*%s*\034) or \034\034\010\009local body:string=string.sub(line,#dashes+1)\010\009local inner:string?=string.match(body,\034^%(%s*(<.*)%)$\034)\010\009if not inner then return nil,\034\034,0,text end\010\009local listFirst:number=start+#dashes+(string.find(body,\034<\034,1,true)::number)-1\010\009return string.sub(text,1,start-1),inner,listFirst,string.sub(text,newline)\010end\010return function(config:string?,written:string,position:number,...):{any}?\010\009local global_completers,local_completers=...\010\009local rows:{any}={}\010\009local seen:{[string]:boolean}={}\010\009local run=function(stage:Stage,stageConfig:string?,text:string,at:number,shift:number):()\010\009\009--One list serves macros and completion:on Luau code,<struct> means its completer use_struct.\010\009\009--A header's plain lines have no --[[Name]] in them.\010\009\009local named=function(name:string):any\010\009\009\009return local_completers and local_completers[name] or global_completers and global_completers[name]\010\009\009end\010\009\009local completer=string.find(text,\034--[[\034,1,true) and named(\034use_\034..stage.name) or named(stage.name)\010\009\009if not completer then return end\010\009\009--One failing completer does not hide the others.\010\009\009local success:boolean,found:any=pcall(completer,stageConfig,text,at,global_completers,local_completers)\010\009\009if not success then warn(\034[Combine] <\034..stage.name..\034>: \034..tostring(found)) return end\010\009\009for _,row in found or {} do\010\009\009\009local first:number,last:number=row[1]+shift,row[2]+shift\010\009\009\009local key:string=first..\034:\034..last..\034:\034..row[3]\010\009\009\009if not seen[key] then\010\009\009\009\009seen[key]=true\010\009\009\009\009table.insert(rows,{first,last,row[3],row[4]})\010\009\009\009end\010\009\009end\010\009end\010\009local fromBinding:boolean=config~=nil and string.find(config,\034<\034,1,true)~=nil\010\009local before:string?,inner:string,listFirst:number,rest:string=splitBody(written)\010\009local stages:{Stage}\010\009local text:string,shift:number=written,0\010\009if fromBinding then\010\009\009stages=parseList(config::string)\010\009\009if before then text,shift=rest,#written-#rest end\010\009elseif before then\010\009\009stages=parseList(inner)\010\009\009text,shift=rest,#written-#rest\010\009elseif string.find(written,\034^%s*%(?%s*<\034) then\010\009\009--A func call's argument is the list itself:complete inside one stage's parentheses.\010\009\009local offset:number=(string.find(written,\034<\034,1,true)::number)-1\010\009\009for _,stage in (parseList(string.sub(written,offset+1))) do\010\009\009\009local first:number=offset+stage.argsFirst\010\009\009\009if stage.args and position>=first and position<=first+#stage.args then\010\009\009\009\009run(stage,nil,stage.args,position-first+1,first-1)\010\009\009\009end\010\009\009end\010\009\009return if #rows>0 then rows else nil\010\009else\010\009\009return nil\010\009end\010\009--Nothing is offered on the list's own line.\010\009if position<=shift then return nil end\010\009for _,stage in stages do\010\009\009run(stage,stage.args,text,position-shift,shift)\010\009end\010\009return if #rows>0 then rows else nil\010end\010"..
			"\1961\029\000\000\006struct--!strict\010--!optimize 2\010type Field={name:string,kind:string,nocast:boolean,optional:boolean,index:number,first:number,last:number}\010type Struct={fields:{Field},byName:{[string]:Field}}\010type Token={kind:string,text:string,first:number,last:number,line:number}\010\010--Each line is \034Type Name\034 or \034[n] Type Name\034.[n] claims that key whatever the order;the others take the\010--free keys from 1 in the order written.\034NOCAST\034 in front means no cast is added for that field.\010--\034?\034 in front means a { } may leave the field out,whatever its type.\010--Returns the struct and lint rows.\010local parseStruct=function(text:string):(Struct,{any})\010\009local struct:Struct={fields={},byName={}}\010\009local rows:{any}={}\010\009local claimed:{[number]:Field}={}\010\009local ordered:{Field}={}\010\009local position:number=1\010\009while position<=#text do\010\009\009local newline:number=string.find(text,\034\092n\034,position,true) or #text+1\010\009\009local line:string=string.sub(text,position,newline-1)\010\009\009local body:string=string.gsub(string.gsub(line,\034%-%-.*$\034,\034\034),\034%s+$\034,\034\034)\010\009\009local lead:number=#(string.match(body,\034^%s*\034) or \034\034)\010\009\009local first:number,last:number=position+lead,position+#body-1\010\009\009position=newline+1\010\009\009body=string.sub(body,lead+1)\010\009\009if body==\034\034 then continue end\010\009\009--The tags NOCAST and ? and the claim [n] may come in any order.\010\009\009local typed:string=body\010\009\009local claim:string?=nil\010\009\009local nocast:boolean,optional:boolean=false,false\010\009\009while true do\010\009\009\009local uncast:string?=string.match(typed,\034^NOCAST%s+(.*)$\034)\010\009\009\009if uncast then nocast,typed=true,uncast continue end\010\009\009\009local loose:string?=string.match(typed,\034^%?%s*(.*)$\034)\010\009\009\009if loose then optional,typed=true,loose continue end\010\009\009\009local number:string?,rest:string=string.match(typed,\034^%[(%d+)%]%s*(.*)$\034)\010\009\009\009if number and not claim then claim,typed=number,rest continue end\010\009\009\009break\010\009\009end\010\009\009local kind:string?,name:string?=string.match(typed,\034^(.-)%s+([%a_][%w_]*)$\034)\010\009\009if not kind or not name or kind==\034\034 then\010\009\009\009table.insert(rows,{first,last,Enum.Severity.Error,\034Write a field as: Type Name, or [n] Type Name\034})\010\009\009\009continue\010\009\009end\010\009\009if struct.byName[name] then\010\009\009\009table.insert(rows,{first,last,Enum.Severity.Error,\034Field \034..name..\034 is declared twice\034})\010\009\009\009continue\010\009\009end\010\009\009local field:Field={name=name,kind=kind,nocast=nocast,optional=optional,index=0,first=first,last=last}\010\009\009struct.byName[name]=field\010\009\009table.insert(struct.fields,field)\010\009\009local wanted:number?=tonumber(claim)\010\009\009if wanted and wanted<1 then\010\009\009\009table.insert(rows,{first,last,Enum.Severity.Error,\034Keys start at 1\034})\010\009\009\009table.insert(ordered,field)\010\009\009elseif wanted and claimed[wanted] then\010\009\009\009table.insert(rows,{first,last,Enum.Severity.Warning,\034[\034..wanted..\034] is already claimed by \034..claimed[wanted].name})\010\009\009\009table.insert(ordered,field)\010\009\009elseif wanted then\010\009\009\009field.index=wanted\010\009\009\009claimed[wanted]=field\010\009\009else\010\009\009\009table.insert(ordered,field)\010\009\009end\010\009end\010\009local free:number=1\010\009for _,field in ordered do\010\009\009while claimed[free] do free+=1 end\010\009\009field.index=free\010\009\009claimed[free]=field\010\009end\010\009return struct,rows\010end\010\010local SYMBOLS:{string}={\034...\034,\034..=\034,\034//=\034,\034::\034,\034==\034,\034~=\034,\034<=\034,\034>=\034,\034..\034,\034//\034,\034+=\034,\034-=\034,\034*=\034,\034/=\034,\034%=\034,\034^=\034,\034->\034}\010--Comments are tokens,so a field anchor can be found;blanks are not.\010local lex=function(text:string):{Token}\010\009local tokens:{Token}={}\010\009local position:number,line:number=1,1\010\009local longEnd=function(open:number):number?\010\009\009local level:string?=string.match(text,\034^%[(=*)%[\034,open)\010\009\009if not level then return nil end\010\009\009local _,finish=string.find(text,\034]\034..level..\034]\034,open+#level+2,true)\010\009\009return finish or #text\010\009end\010\009while position<=#text do\010\009\009local char:string=string.sub(text,position,position)\010\009\009if string.match(char,\034%s\034) then\010\009\009\009if char==\034\092n\034 then line+=1 end\010\009\009\009position+=1\010\009\009\009continue\010\009\009end\010\009\009local kind:string,last:number=\034symbol\034,position\010\009\009if string.sub(text,position,position+1)==\034--\034 then\010\009\009\009kind=\034comment\034\010\009\009\009last=longEnd(position+2) or ((string.find(text,\034\092n\034,position,true) or #text+1)-1)\010\009\009elseif char==\034\092\034\034 or char==\034'\034 or char==\034`\034 then\010\009\009\009kind=\034string\034\010\009\009\009local scan:number=position+1\010\009\009\009while scan<=#text do\010\009\009\009\009local found:string=string.sub(text,scan,scan)\010\009\009\009\009if found==\034\092\092\034 then scan+=2 continue end\010\009\009\009\009if found==char or found==\034\092n\034 and char~=\034`\034 then break end\010\009\009\009\009scan+=1\010\009\009\009end\010\009\009\009last=math.min(scan,#text)\010\009\009elseif char==\034[\034 and longEnd(position) then\010\009\009\009kind=\034string\034\010\009\009\009last=longEnd(position)::number\010\009\009elseif string.match(char,\034[%a_]\034) then\010\009\009\009kind=\034name\034\010\009\009\009local _,finish=string.find(text,\034^[%w_]+\034,position)\010\009\009\009last=finish::number\010\009\009elseif string.match(char,\034%d\034) or char==\034.\034 and string.match(text,\034^%.%d\034,position) then\010\009\009\009kind=\034number\034\010\009\009\009local _,finish=string.find(text,\034^[%w_%.]+\034,position)\010\009\009\009last=finish::number\010\009\009else\010\009\009\009for _,symbol in SYMBOLS do\010\009\009\009\009if string.sub(text,position,position+#symbol-1)==symbol then last=position+#symbol-1 break end\010\009\009\009end\010\009\009end\010\009\009local word:string=string.sub(text,position,last)\010\009\009table.insert(tokens,{kind=kind,text=word,first=position,last=last,line=line})\010\009\009for _ in string.gmatch(word,\034\092n\034) do line+=1 end\010\009\009position=last+1\010\009end\010\009return tokens\010end\010\010local anchorName=function(token:Token?):string?\010\009return if token and token.kind==\034comment\034 then string.match(token.text,\034^%-%-%[%[%s*([%a_][%w_]*)%s*%]%]$\034) else nil\010end\010local nextCode=function(tokens:{Token},index:number):number\010\009index+=1\010\009while tokens[index] and tokens[index].kind==\034comment\034 do index+=1 end\010\009return index\010end\010--An \034if\034 after one of these is an expression,which has no \034end\034.\010local BEFORE_EXPRESSION:{[string]:boolean}={[\034=\034]=true,[\034(\034]=true,[\034,\034]=true,[\034{\034]=true,[\034[\034]=true,[\034return\034]=true,[\034and\034]=true,[\034or\034]=true,[\034not\034]=true,[\034..\034]=true,[\034+\034]=true,[\034-\034]=true,[\034*\034]=true,[\034/\034]=true,[\034==\034]=true,[\034~=\034]=true,[\034<\034]=true,[\034>\034]=true,[\034<=\034]=true,[\034>=\034]=true}\010--The first token of each entry of the constructor opened at open,and where it closes if it does.\010local entries=function(tokens:{Token},open:number):({number},number?)\010\009local starts:{number}={}\010\009local depth:number,blocks:number=1,0\010\009local previous:string,fresh:boolean=\034{\034,true\010\009local index:number=nextCode(tokens,open)\010\009while tokens[index] do\010\009\009local word:string=tokens[index].text\010\009\009if fresh and word~=\034}\034 then table.insert(starts,index) end\010\009\009fresh=false\010\009\009if word==\034function\034 then blocks+=1\010\009\009elseif blocks>0 and (word==\034do\034 or word==\034if\034 and not BEFORE_EXPRESSION[previous]) then blocks+=1\010\009\009elseif blocks>0 and word==\034end\034 then blocks-=1\010\009\009elseif word==\034{\034 or word==\034(\034 or word==\034[\034 then depth+=1\010\009\009elseif word==\034}\034 or word==\034)\034 or word==\034]\034 then\010\009\009\009depth-=1\010\009\009\009if depth==0 then return starts,index end\010\009\009elseif (word==\034,\034 or word==\034;\034) and depth==1 and blocks==0 then fresh=true end\010\009\009previous=word\010\009\009index=nextCode(tokens,index)\010\009end\010\009return starts,nil\010end\010--The \034{\034 given to the variable named at index on its own line,if any.\010local constructorAt=function(tokens:{Token},index:number):number?\010\009local scan:number=index+1\010\009while tokens[scan] and tokens[scan].line==tokens[index].line do\010\009\009if tokens[scan].text==\034=\034 then\010\009\009\009local open:number=nextCode(tokens,scan)\010\009\009\009return if tokens[open] and tokens[open].text==\034{\034 then open else nil\010\009\009end\010\009\009scan+=1\010\009end\010\009return nil\010end\010local findHeader=function(name:string,first:{[string]:string}?,second:{[string]:string}?):string?\010\009local wanted:string=string.lower(name..\034_struct\034)\010\009for _,set in {first or {},second or {}} do\010\009\009for key,text in set do\010\009\009\009if string.lower(key)==wanted then return text end\010\009\009end\010\009end\010\009return nil\010end\010return function(text:string):{any}?\010\009local _,rows=parseStruct(text)\010\009return if #rows>0 then rows else nil\010end\010"..
			"\196-\018\000\000\007Combine--!strict\010--!optimize 2\010type Stage={name:string,args:string?,first:number,last:number,argsFirst:number}\010\010--The close that matches the open at \034from\034,skipping quoted strings.\010local matching=function(text:string,from:number,open:string,close:string):number?\010\009local depth:number,position:number=0,from\010\009while position<=#text do\010\009\009local char:string=string.sub(text,position,position)\010\009\009if char==\034\092\034\034 or char==\034'\034 or char==\034`\034 then\010\009\009\009position+=1\010\009\009\009while position<=#text do\010\009\009\009\009local inner:string=string.sub(text,position,position)\010\009\009\009\009if inner==\034\092\092\034 then position+=1 elseif inner==char then break end\010\009\009\009\009position+=1\010\009\009\009end\010\009\009elseif char==open then\010\009\009\009depth+=1\010\009\009elseif char==close and not (close==\034>\034 and string.sub(text,position-1,position-1)==\034-\034) then\010\009\009\009depth-=1\010\009\009\009if depth==0 then return position end\010\009\009end\010\009\009position+=1\010\009end\010\009return nil\010end\010\010--Returns the stages,then the first problem as {first,last,message}.\010local parseList=function(text:string):({Stage},{any}?)\010\009local stages:{Stage}={}\010\009local position:number=1\010\009while true do\010\009\009position=string.find(text,\034[^%s,]\034,position) or #text+1\010\009\009if position>#text then return stages,nil end\010\009\009if string.sub(text,position,position)~=\034<\034 then return stages,{position,#text,\034Expected <Name>\034} end\010\009\009local close:number?=matching(text,position,\034<\034,\034>\034)\010\009\009if not close then return stages,{position,#text,\034Missing >\034} end\010\009\009local stage:Stage={name=string.sub(text,position+1,close-1),args=nil,first=position,last=close,argsFirst=close+1}\010\009\009position=string.find(text,\034%S\034,close+1) or #text+1\010\009\009if string.sub(text,position,position)==\034(\034 then\010\009\009\009local finish:number?=matching(text,position,\034(\034,\034)\034)\010\009\009\009stage.argsFirst=position+1\010\009\009\009--An unfinished list still completes inside its parentheses.\010\009\009\009stage.args=string.sub(text,position+1,(finish or #text+1)-1)\010\009\009\009table.insert(stages,stage)\010\009\009\009if not finish then return stages,{position,#text,\034Missing )\034} end\010\009\009\009position=finish+1\010\009\009else\010\009\009\009table.insert(stages,stage)\010\009\009end\010\009\009position=string.find(text,\034%S\034,position) or #text+1\010\009\009if position<=#text and string.sub(text,position,position)~=\034,\034 then\010\009\009\009return stages,{position,#text,\034Expected , between entries\034}\010\009\009end\010\009end\010end\010\010--Splits a region or header body that starts with (<a>,<b>) in a long comment of any level,or on a line\010--as --(<a>,<b>) or bare.\010--Returns what comes before it,the list without its parentheses,where the list starts,and the rest.\010local splitBody=function(text:string):(string?,string,number,string)\010\009local start:number=string.find(text,\034%S\034) or #text+1\010\009local level:string?=string.match(text,\034^%-%-%[(=*)%[\034,start)\010\009if level then\010\009\009local open:number=start+#level+4\010\009\009local close:number?=string.find(text,\034]\034..level..\034]\034,open,true)\010\009\009if not close then return nil,\034\034,0,text end\010\009\009local listed:string?=string.match(string.sub(text,open,close-1),\034^%s*%(%s*(<.*)%)%s*$\034)\010\009\009if not listed then return nil,\034\034,0,text end\010\009\009return string.sub(text,1,start-1),listed,(string.find(text,\034<\034,open,true)::number),string.sub(text,close+#level+2)\010\009end\010\009local newline:number=string.find(text,\034\092n\034,start,true) or #text+1\010\009local line:string=string.gsub(string.sub(text,start,newline-1),\034%s+$\034,\034\034)\010\009local dashes:string=string.match(line,\034^%-*%s*\034) or \034\034\010\009local body:string=string.sub(line,#dashes+1)\010\009local inner:string?=string.match(body,\034^%(%s*(<.*)%)$\034)\010\009if not inner then return nil,\034\034,0,text end\010\009local listFirst:number=start+#dashes+(string.find(body,\034<\034,1,true)::number)-1\010\009return string.sub(text,1,start-1),inner,listFirst,string.sub(text,newline)\010end\010return function(text:string):{any}?\010\009local before:string?,inner:string,listFirst:number,rest:string=splitBody(text)\010\009if not before then return {{1,math.max(1,#text),Enum.Severity.Error,\034Write the list on the first line:--(<a>,<b>)\034}} end\010\009local rows:{any}={}\010\009local stages,problem=parseList(inner)\010\009if problem then table.insert(rows,{listFirst+problem[1]-1,listFirst+problem[2]-1,Enum.Severity.Error,problem[3]}) end\010\009local shift:number=#text-#rest\010\009for _,stage in stages do\010\009\009local nameFirst:number,nameLast:number=listFirst+stage.first-1,listFirst+stage.last-1\010\009\009local source:string?=(_G::any).Include.GetLinter(stage.name)\010\009\009local success:boolean,found:any=false,\034No global linter <\034..stage.name..\034>\034\010\009\009if source then\010\009\009\009local chunk,failure=loadstring(source,stage.name)\010\009\009\009if chunk then success,found=pcall(function() return chunk()(rest) end) else found=failure end\010\009\009end\010\009\009if not success then\010\009\009\009table.insert(rows,{nameFirst,nameLast,Enum.Severity.Error,tostring(found)})\010\009\009\009continue\010\009\009end\010\009\009for _,row in found or {} do\010\009\009\009table.insert(rows,{row[1]+shift,row[2]+shift,row[3],row[4]})\010\009\009end\010\009end\010\009return if #rows>0 then rows else nil\010end\010")
		local seeded=buffer.create(buffer.len(buff)+buffer.len(entries))
		buffer.copy(seeded,0,buff)
		buffer.copy(seeded,buffer.len(buff),entries)
		buff=seeded
	end
	LoadedYSHD=buff
	SaveDelay=delay
	AutoSave=bit32.btest(flags,1)
	ScriptAnalisis_bool=bit32.btest(flags,2)
	VolumeEnabled=bit32.btest(flags,4)
	Path_String=syncPath
	SoundVolumeMult=volume
end

temp = Instance.new("Sound")
local Play = temp.Play
Destroy(temp)
local PlaySound = function(id:string,volume:number):()
	if not VolumeEnabled then return end
	local sound = Instance.new("Sound")
	sound.SoundId=id
	sound.Volume=volume*SoundVolumeMult
	sound.Parent=Widget
	Play(sound)
	task.delay(10,Destroy,sound)
end

local def_tab = {game}::{Instance}
local Path_Parsed = def_tab


local FindService = game.FindService
local FindFirstChild = game.FindFirstChild

local ParsePath_func = function(Path:string):()
	if Path=="" then
		Path_Parsed=def_tab
		return
	end
	local HierarchyStart = 1
	local t = {}::{Instance}
	local t_index = 1

	while true do
		local SeparatorStart, SeparatorEnd = string.find(Path, "[,;]", HierarchyStart)

		local HierarchyEnd = SeparatorStart and (SeparatorStart - 1) or #Path

		local DotStart = string.find(Path, "[%.%[]", HierarchyStart)
		if DotStart and DotStart>HierarchyEnd then DotStart=nil end
		local LookupEnd = DotStart and (DotStart - 1) or HierarchyEnd

		--ROOT
		local Root = string.sub(Path, HierarchyStart, LookupEnd)

		local RootService:unknown = if Root=="game" then game elseif Root=="workspace" then workspace else FindFirstChild(game,Root)
		if not RootService then
			RootService = FindService(game,Root)
		end

		local i = LookupEnd + 1

		while i <= HierarchyEnd do
			local Char = string.sub(Path, i, i)

			if Char == "." then
				local NextDot = string.find(Path, ".", i + 1, true)
				local NextBracket = string.find(Path, "[", i + 1, true)

				local End = HierarchyEnd + 1

				if NextDot and NextDot < End then
					End = NextDot
				end

				if NextBracket and NextBracket < End then
					End = NextBracket
				end

				local Field = string.sub(Path, i + 1, End - 1)
				RootService = (RootService::{[string]:unknown})[Field]

				i = End

			elseif Char == "[" then
				local StringStart = i + 2
				local StringEnd = string.find(Path, "\"]", StringStart, true)::number

				local Index = string.sub(Path, StringStart, StringEnd - 1)
				RootService = (RootService::{[string]:unknown})[Index]

				i = StringEnd + 2
			else
				i += 1
			end
		end

		if typeof(RootService)~="Instance" then error("Path must resolve to an Instance",0) end
		t[t_index]=RootService
		t_index+=1
		if not SeparatorEnd then
			break
		end

		HierarchyStart = SeparatorEnd + 1
	end
	Path_Parsed=t
end
local IsValidPath = pcall(ParsePath_func,Path_String)

local path = Instance.new("TextBox") do
	path.BackgroundTransparency=1
	path.ClearTextOnFocus=false
	path.ClipsDescendants=true
	path.FontFace=Font_
	path.PlaceholderText="game"
	path.Position=UDim2.fromOffset(200,0)
	path.Size=UDim2.new(1,-450,0,50)
	path.Text=Path_String
	if IsValidPath then
		path.TextColor3=BrightText
	else
		path.TextColor3=Color3_Red
	end
	path.PlaceholderColor3=DimmedText
	path.TextSize=22
	path.Parent=ActionBarBG
end
local Export = Instance.new("ImageButton") do
	Export.BackgroundTransparency=1
	Export.Image="rbxassetid://88272104939493"
	Export.Position=UDim2.new(1,-150,0,0)
	Export.Size=UDim2_50
	Export.Parent=ActionBarBG
	ImageButton_Hover(Export,"Export library entries and settings")
end
local Import = Instance.new("ImageButton") do
	Import.BackgroundTransparency=1
	Import.Image="rbxassetid://121989097272758"
	Import.Position=UDim2.new(1,-200,0,0)
	Import.Size=UDim2_50
	Import.Parent=ActionBarBG
	ImageButton_Hover(Import,"Import a YSHD or JSON library")
end
local SearchBar_Text = ""
local SearchBar = Instance.new("TextBox") do
	SearchBar.BackgroundColor3=BorderColor
	SearchBar.BorderSizePixel=0
	SearchBar.FontFace=Font_
	SearchBar.PlaceholderText="Search library"
	SearchBar.Position=UDim2.fromOffset(0,80)
	SearchBar.ClearTextOnFocus=false
	SearchBar.Size=UDim2.new(1,0,0,34)
	SearchBar.Text=""
	SearchBar.TextColor3=BrightText
	SearchBar.PlaceholderColor3=DimmedText
	SearchBar.TextSize=24
	SearchBar.Parent=TopBarContent
end
local SyncCodeButton = Instance.new("ImageButton") do
	SyncCodeButton.BackgroundTransparency=1
	SyncCodeButton.Image="rbxassetid://125804483526342"
	SyncCodeButton.Position=UDim2.new(1,-250,0,0)
	SyncCodeButton.Size=UDim2_50
	SyncCodeButton.Parent=ActionBarBG
	ImageButton_Hover(SyncCodeButton,"Sync Scripts")
end
local Settings = Instance.new("ImageButton") do
	Settings.BackgroundTransparency=1
	Settings.Image="rbxassetid://128557755416943"
	Settings.Position=UDim2.new(1,-50,0,0)
	Settings.Size=UDim2_50
	Settings.Parent=ActionBarBG
	ImageButton_Hover(Settings,"Open Settings")
end
--}

--Keep the original toolbar groups and path together; only narrow widgets scroll.
do
	local row=Instance.new("Frame")
	row.BackgroundTransparency=1
	row.Size=UDim2.new(1,0,0,50)
	local constraint=Instance.new("UISizeConstraint")
	constraint.MinSize=Vector2.new(650,50)
	constraint.Parent=row
	NewHeader.Parent=row
	ViewHeader.Parent=row
	SaveHeader.Parent=row
	DeleteHeader.Parent=row
	SyncCodeButton.Parent=row
	Import.Parent=row
	Export.Parent=row
	ScriptAnalisis.Parent=row
	Settings.Parent=row
	path.Parent=row
	row.Parent=ActionBarBG
end

local SelectedHeader:ImageButton?=nil
local SelectedHeader_string:string?=nil
local LibrarySources = {}::{{[string]:string}}
local LibraryRows = {}::{{[string]:ImageButton}}
local LibraryLower = {}::{{[string]:string}}
local LibraryEditors = {}::{{[string]:LuaSourceContainer}}
for kind=1,4 do LibrarySources[kind]={};LibraryRows[kind]={};LibraryLower[kind]={};LibraryEditors[kind]={} end
local Header_List_Code=LibrarySources[1]
local Function_List_Code=LibrarySources[2]
local LibraryViews = {}::{[LuaSourceContainer]:boolean}
local ImportEditors={}::{[LuaSourceContainer]:(ScriptDocument)->()}
local LibraryCount = {0,0,0,0}
local LibraryChanged:(()->())?=nil
local ProviderUnload:(()->())?=nil

type MacroEnvironment={[string]:unknown}
type LintRows={{number|string|Enum.Severity}}
type MacroRun=(string?,{[string]:string},{[string]:string},{[string]:MacroRun},{[string]:MacroRun},MacroEnvironment,boolean,buffer,number,LuaSourceContainer?)->(string?,LintRows?)
type MacroFunctions={[string]:MacroRun}
--#header<Compiled_struct>
--[====[[1] string Source
[2] MacroRun Run]====]
type CompiledEntry={string|MacroRun}
type CompiledMap={[string]:CompiledEntry}
local MacroCache={}::CompiledMap
local DocumentMacros={}::{[ScriptDocument]:CompiledMap}

local ThemeCallbacks={function(theme:StudioTheme):()
	Main.BackgroundColor3=GetColor(theme,Enum.StudioStyleGuideColor.MainBackground)
	Hint.BorderColor3=GetColor(theme,Enum.StudioStyleGuideColor.ScriptWhitespace)
	local _SelectionColor = GetColor(theme,Enum.StudioStyleGuideColor.ScriptSelectionBackground)
	SelectionColor=_SelectionColor
	local SelectedHeader = SelectedHeader
	if SelectedHeader then
		SelectedHeader.BackgroundColor3=_SelectionColor
	end
	local _Tab = GetColor(theme,Enum.StudioStyleGuideColor.Tab)
	Tab=_Tab
	local _BrightText = GetColor(theme,Enum.StudioStyleGuideColor.BrightText)
	BrightText=_BrightText
	HeaderViewport.ScrollBarImageColor3=_BrightText
	ActionBarBG.ScrollBarImageColor3=_BrightText
	Headers_List.ScrollBarImageColor3=_BrightText
	if IsValidPath then
		path.TextColor3=_BrightText
	end
	SearchBar.TextColor3=_BrightText
	for i,v in BrightText_Header_Labels do
		v.TextColor3=_BrightText
	end

	local _BorderColor = GetColor(theme,Enum.StudioStyleGuideColor.Border)
	BorderColor=_BorderColor

	ActionBarBG.BackgroundColor3=_BorderColor
	SearchBar.BackgroundColor3=_BorderColor

	for section=1,4 do
		local rows=LibraryRows[section]
		for _,Header in rows do
			Header.BackgroundColor3=_Tab
			Header.BorderColor3=_BorderColor
		end
	end
	if SelectedHeader then SelectedHeader.BackgroundColor3=_SelectionColor end
	local _DimmedText = GetColor(theme,Enum.StudioStyleGuideColor.DimmedText)
	DimmedText=_DimmedText
	path.PlaceholderColor3=_DimmedText
	SearchBar.PlaceholderColor3=_DimmedText

end}
local ThemeChangeConnection=Connect(Studio.ThemeChanged,function():()
	local theme=Studio.Theme::StudioTheme
	StudioTheme=theme
	for _,callback in ThemeCallbacks do callback(theme) end
end)
local Disconnect = ThemeChangeConnection.Disconnect::index<RBXScriptConnection,"Disconnect">
local ZIndex_Focus:number = 1
local DragFrame=game:GetService("RunService").PreRender

--Floating title bar, opaque body, and a scrollable interior for small widgets.
local CreateWindow = function(Title_Text:string):(Frame,ImageButton)
	ClearButtonHover()
	ZIndex_Focus+=1
	local bar=Instance.new("ImageButton")
	bar.Active=true
	bar.ClipsDescendants=false
	bar.AutoButtonColor=false
	bar.BackgroundColor3=WIndow_Bar_Color
	bar.BackgroundTransparency=0
	bar.BorderSizePixel=0
	bar.Size=UDim2.fromOffset(420,25)
	bar.Position=UDim2.fromOffset(math.max(0,(Main.AbsoluteSize.X-420)*0.5),math.min(50,math.max(0,Main.AbsoluteSize.Y-25)))
	bar.ZIndex=ZIndex_Focus
	local scroll=Instance.new("ScrollingFrame")
	scroll.Active=true
	scroll.BackgroundColor3=Color3_White
	scroll.BackgroundTransparency=0
	scroll.BorderSizePixel=0
	scroll.Position=UDim2.fromOffset(0,25)
	scroll.Size=UDim2.fromOffset(420,150)
	scroll.CanvasSize=UDim2.fromOffset(420,150)
	scroll.ScrollingDirection=Enum.ScrollingDirection.XY
	scroll.ScrollBarThickness=6
	scroll.ScrollBarImageColor3=Color3_Black
	scroll.Parent=bar
	local content=Instance.new("Frame")
	content.BackgroundTransparency=1
	content.Size=UDim2.fromOffset(420,150)
	content.Parent=scroll
	local window=Instance.new("Frame")
	window.BackgroundColor3=Color3_White
	window.BackgroundTransparency=0
	window.BorderSizePixel=0
	window.Size=UDim2.new(1,0,0,150)
	window.Parent=content
	do--Visuals only
		--[Children] {
		local UIStroke = Instance.new("UIStroke") do
			UIStroke.BorderOffset=UDim_new_0_2
			UIStroke.Transparency=0.9
			UIStroke.ZIndex=9
			UIStroke.Parent=scroll
		end
		local UIStroke_1 = Instance.new("UIStroke") do
			UIStroke_1.BorderOffset=UDim_new_0_1
			UIStroke_1.Transparency=0.75
			UIStroke_1.ZIndex=9
			UIStroke_1.Parent=scroll
		end
		local UIStroke_2 = Instance.new("UIStroke") do
			UIStroke_2.Transparency=0.5
			UIStroke_2.ZIndex=9
			UIStroke_2.Parent=scroll
		end
		local UIStroke_3 = Instance.new("UIStroke") do
			UIStroke_3.BorderOffset=UDim_new_0_3
			UIStroke_3.Transparency=0.95
			UIStroke_3.ZIndex=9
			UIStroke_3.Parent=scroll
		end
		local UIGradient = Instance.new("UIGradient") do
			UIGradient.Color=Window_Gradient
			UIGradient.Rotation=69
			UIGradient.Parent=window
		end

		local UIGradient_1 = Instance.new("UIGradient") do
			UIGradient_1.Color=Window_Bar_Gradient
			UIGradient_1.Rotation=90
			UIGradient_1.Parent=bar
		end
		local UIStroke_4 = Instance.new("UIStroke") do
			UIStroke_4.BorderOffset=UDim_new_0_2
			UIStroke_4.Transparency=0.9
			UIStroke_4.ZIndex=9
			UIStroke_4.Parent=bar
		end
		local UIStroke_5 = Instance.new("UIStroke") do
			UIStroke_5.BorderOffset=UDim_new_0_1
			UIStroke_5.Transparency=0.75
			UIStroke_5.ZIndex=9
			UIStroke_5.Parent=bar
		end
		local UIStroke_6 = Instance.new("UIStroke") do
			UIStroke_6.Transparency=0.5
			UIStroke_6.ZIndex=9
			UIStroke_6.Parent=bar
		end
		local UIStroke_7 = Instance.new("UIStroke") do
			UIStroke_7.BorderOffset=UDim_new_0_3
			UIStroke_7.Transparency=0.95
			UIStroke_7.ZIndex=9
			UIStroke_7.Parent=bar
		end
	end
	local title=Instance.new("TextLabel")
	title.BackgroundTransparency=1
	title.FontFace=Window_Font
	title.Text=Title_Text
	title.TextColor3=BrightText
	title.TextSize=25
	title.ClipsDescendants=true
	title.TextXAlignment=Enum.TextXAlignment.Left
	title.TextTruncate=Enum.TextTruncate.SplitWord
	title.Position=UDim2.fromOffset(10,0)
	title.Size=UDim2.new(1,-37,1,0)
	title.Parent=bar
	local titleConstraint=Instance.new("UITextSizeConstraint")
	titleConstraint.MaxTextSize=20
	titleConstraint.Parent=title
	local close=Instance.new("ImageButton")
	close.AnchorPoint=Vector2.xAxis
	close.BackgroundTransparency=1
	close.Image="rbxassetid://104761038953301"
	close.Position=UDim2.new(1,-2,0,2)
	close.Size=UDim2.fromOffset(21,21)
	close.Parent=bar
	ImageButton_Hover(close,"Close Window")
	Connect(close.MouseButton1Click,function():() Destroy(bar) end)
	local x:number=bar.Position.X.Offset
	local y:number=bar.Position.Y.Offset
	local maxX:number=0
	local maxY:number=0
	local ResizeWindow = function():()
		local size=Main.AbsoluteSize
		local width=math.min(420,size.X)
		maxX=math.max(0,size.X-width)
		maxY=math.max(0,size.Y-25)
		x=math.clamp(x,0,maxX)
		y=math.clamp(y,0,maxY)
		local height=window.Size.Y.Offset
		local canvasSize=UDim2.fromOffset(420,height)
		content.Size=canvasSize
		scroll.CanvasSize=canvasSize
		bar.Size=UDim2.fromOffset(width,25)
		bar.Position=UDim2.fromOffset(x,y)
		scroll.Size=UDim2.fromOffset(width,math.min(height,math.max(0,size.Y-25)))
	end
	local resizeConnection=Connect(GetPropertyChangedSignal(Main,"AbsoluteSize"),ResizeWindow)
	Connect(GetPropertyChangedSignal(window,"Size"),ResizeWindow)
	local dragConnection:RBXScriptConnection?=nil
	local releaseConnection:RBXScriptConnection?=nil
	local StopDrag = function():()
		if dragConnection then Disconnect(dragConnection);dragConnection=nil end
		if releaseConnection then Disconnect(releaseConnection);releaseConnection=nil end
		if PopupDragOwner==bar then PopupDragOwner=nil end
	end
	Connect(bar.InputBegan,function(input:InputObject):()
		if input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
		ZIndex_Focus+=1
		bar.ZIndex=ZIndex_Focus
		local pointer=GetRelativeMousePosition(Widget)
		local lastX,lastY=pointer.X,pointer.Y
		StopDrag()
		ClearButtonHover()
		PopupDragOwner=bar
		releaseConnection=Connect(GetPropertyChangedSignal(input,"UserInputState"),function():()
			local state=input.UserInputState
			if state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then StopDrag() end
		end)
		dragConnection=Connect(DragFrame,function():()
			local nextPointer=GetRelativeMousePosition(Widget)
			local nextX,nextY=nextPointer.X,nextPointer.Y
			if nextX==lastX and nextY==lastY then return end
			x=math.clamp(x+nextX-lastX,0,maxX)
			y=math.clamp(y+nextY-lastY,0,maxY)
			lastX,lastY=nextX,nextY
			bar.Position=UDim2.fromOffset(x,y)
		end)
	end)
	local focusConnection=Connect(Widget.WindowFocusReleased,StopDrag)
	Once(bar.Destroying,function():()
		Disconnect(resizeConnection)
		Disconnect(focusConnection)
		StopDrag()
	end)
	bar.Parent=Main
	ResizeWindow()
	return window,bar
end


local CreateWarningWindow = function(Window:Frame,Text:string,Icon:string):TextButton
	local Warning_Text = Instance.new("TextLabel") do
		Warning_Text.AnchorPoint=Vector2_Half_Zero
		Warning_Text.BackgroundTransparency=1
		Warning_Text.FontFace=Font_
		Warning_Text.Position=AreYouSure_Pos
		Warning_Text.Size=AreYouSure_Size
		Warning_Text.Text=Text
		Warning_Text.TextColor3=Color3_Black
		Warning_Text.TextScaled=true
		Warning_Text.ZIndex=10
		Warning_Text.Parent=Window
	end
	local Warning = Instance.new("ImageLabel") do
		Warning.AnchorPoint=Vector2_Half
		Warning.BackgroundTransparency=1
		Warning.Image=Icon
		Warning.Position=Warning_Pos
		Warning.Size=Warning_Size
		Warning.ZIndex=10
	end
	--[Children] {
	local UISizeConstraint = Instance.new("UISizeConstraint") do
		UISizeConstraint.MaxSize=Vector2_50
		UISizeConstraint.Parent=Warning
	end
	Instance.new("UIAspectRatioConstraint",Warning)
	--}
	Warning.Parent=Window

	local Ok = Instance.new("TextButton") do
		Ok.AnchorPoint=Vector2_Half_One
		Ok.BackgroundColor3=Color3_White
		Ok.BorderSizePixel=0
		Ok.FontFace=Font_
		Ok.Position=Ok_Pos
		Ok.Size=Ok_Size
		Ok.Text="Ok"
		Ok.TextColor3=Color3_Black
		Ok.TextSize=50
		Ok.ZIndex=10
	end
	--[Children] {
	local UIGradient = Instance.new("UIGradient") do
		UIGradient.Color=Window_Gradient
		UIGradient.Rotation=-90
		UIGradient.Parent=Ok
	end
	local UIStroke = Instance.new("UIStroke") do
		UIStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		UIStroke.BorderOffset=UDim_new_0_2
		UIStroke.Transparency=0.9
		UIStroke.ZIndex=9
		UIStroke.Parent=Ok
	end
	local UIStroke_1 = Instance.new("UIStroke") do
		UIStroke_1.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		UIStroke_1.BorderOffset=UDim_new_0_1
		UIStroke_1.Transparency=0.75
		UIStroke_1.ZIndex=9
		UIStroke_1.Parent=Ok
	end
	local UIStroke_2 = Instance.new("UIStroke") do
		UIStroke_2.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		UIStroke_2.Transparency=0.5
		UIStroke_2.ZIndex=9
		UIStroke_2.Parent=Ok
	end
	local UIStroke_3 = Instance.new("UIStroke") do
		UIStroke_3.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		UIStroke_3.BorderOffset=UDim_new_0_3
		UIStroke_3.Transparency=0.95
		UIStroke_3.ZIndex=9
		UIStroke_3.Parent=Ok
	end
	Ok.Parent=Window
	return Ok
end

--Byte-equivalent fuzzy scores; reuse three rows across every candidate.
local FindBestGuess = function<T>(input:string,Dict:{[string]:T},alloc:number):{T}
	local values=table.create(alloc)::{T}
	local scores=table.create(alloc)::{number}
	local length=#input
	local bytes:{number}?=nil
	local older:{number}?=nil
	local previous:{number}?=nil
	local current:{number}?=nil
	if length>0 then
		bytes=table.create(length)::{number}
		for i=1,length do (bytes::{number})[i]=string.byte(input,i) end
		older=table.create(length+1)::{number}
		previous=table.create(length+1)::{number}
		current=table.create(length+1)::{number}
	end
	local count=0
	for candidate,original in Dict do
		count+=1
		values[count]=original
		local size=#candidate
		local score:number
		if length==0 then score=size
		elseif size==0 then score=length
		else
			local a=older::{number}
			local b=previous::{number}
			local c=current::{number}
			local inputBytes=bytes::{number}
			for i=1,length+1 do b[i]=i-1 end
			local previousByte=0
			for j=1,size do
				local byte=string.byte(candidate,j)
				c[1]=j
				for i=1,length do
					local cost=if inputBytes[i]==byte then 0 else 1
					local best=math.min(b[i+1]+1,c[i]+1,b[i]+cost)
					if j>1 and i>1 and inputBytes[i]==previousByte and inputBytes[i-1]==byte then best=math.min(best,a[i-1]+1) end
					c[i+1]=best
				end
				a,b,c=b,c,a
				previousByte=byte
			end
			score=b[length+1]
			older,previous,current=a,b,c
		end
		if string.sub(candidate,1,length)==input or string.sub(input,1,size)==candidate then score-=2 end
		if string.find(candidate,input,1,true) or string.find(input,candidate,1,true) then score-=1 end
		scores[count]=score+math.abs(size-length)*0.25
	end
	if count<32 then
		for i=1,count-1 do
			local best=i
			for j=i+1,count do if scores[j]<scores[best] then best=j end end
			if best~=i then scores[i],scores[best]=scores[best],scores[i];values[i],values[best]=values[best],values[i] end
		end
	else
		--In-place heapsort: no comparator closure or per-entry score records.
		for i=count//2,1,-1 do
			local root=i
			while root*2<=count do
				local child=root*2
				if child<count and scores[child]<scores[child+1] then child+=1 end
				if scores[root]>=scores[child] then break end
				scores[root],scores[child]=scores[child],scores[root]
				values[root],values[child]=values[child],values[root]
				root=child
			end
		end
		for finish=count,2,-1 do
			scores[1],scores[finish]=scores[finish],scores[1]
			values[1],values[finish]=values[finish],values[1]
			local root=1
			local limit=finish-1
			while root*2<=limit do
				local child=root*2
				if child<limit and scores[child]<scores[child+1] then child+=1 end
				if scores[root]>=scores[child] then break end
				scores[root],scores[child]=scores[child],scores[root]
				values[root],values[child]=values[child],values[root]
				root=child
			end
		end
	end
	return values
end

local UDim2_new1_i14_0_50 = UDim2.new(1,-14,0,50)
local UDim2_new1_i10_1_0 = UDim2.new(1,-10,1,0)




local ResizeWidget = function(size:Vector2):()
	local height=math.min(114,math.max(0,size.Y-14))
	HeaderViewport.Size=UDim2.new(1,0,0,height)
	HeaderViewport.CanvasSize=UDim2.fromOffset(0,114)
	HeaderViewport.CanvasPosition=Vector2.new(0,math.clamp(HeaderViewport.CanvasPosition.Y,0,114-height))
	TopBarContent.Size=UDim2.fromOffset(math.max(0,size.X-(if height<114 then 6 else 0)),114)
	Headers_List.Position=UDim2.fromOffset(0,height)
	Headers_List.Size=UDim2.new(1,0,1,-height)
end
local ResizeConnection=Connect(GetPropertyChangedSignal(Widget,"AbsoluteSize"),function():() ResizeWidget(Widget.AbsoluteSize) end)
ResizeWidget(Widget.AbsoluteSize)

local LibraryMode=0 --Headers, functions, completers, linters.
local VisibleLibraryMode=-1
local RefreshLibrary = function():()
	local section=LibraryMode+1
	local rows=LibraryRows[section]
	if VisibleLibraryMode~=LibraryMode then
		for kind=1,4 do
			local visible=kind==section
			for _,row in LibraryRows[kind] do row.Visible=visible end
		end
		VisibleLibraryMode=LibraryMode
	end
	local count=LibraryCount[section]
	for i,name in FindBestGuess(SearchBar_Text,LibraryLower[section],count) do rows[name].Position=UDim2.fromOffset(0,(i-1)*50) end
	Headers_List.CanvasSize=UDim2.fromOffset(0,count*50)
	Headers_List.CanvasPosition=Vector2.zero
end
--#header<LibraryTabButton>
--[====[local @button@=Instance.new("TextButton") do
 @button@.Text=@label@
 @button@.Position=UDim2.new(@offset@/550,0,0,0)
 @button@.Size=UDim2.new(@width@/550,0,0,30)
 @button@.FontFace=Font_
 @button@.TextSize=20
 @button@.BackgroundTransparency=0.15
 @button@.TextColor3=BrightText
 @button@.BackgroundColor3=Tab
 @button@.BorderColor3=BorderColor
 @button@.Parent=row
end]====]
--#header<LibraryTabClick>
--[====[Connect(@button@.MouseButton1Click,function():()
 LibraryMode=@mode@
 if SelectedHeader then SelectedHeader.BackgroundColor3=Tab end
 SelectedHeader=nil
 SelectedHeader_string=nil
 RefreshLibrary()
end)]====]
--#header<LibraryTabColor>
--[====[@button@.TextColor3=BrightText
@button@.BackgroundColor3=Tab
@button@.BorderColor3=BorderColor]====]
--#def_func<LibraryTab>(value:string,headers:{[string]:string},local_headers:{[string]:string},global_functions,local_functions,env,returns,ast,index,script)
--[====[
local button,label,offset,width,mode=string.match(value,"^(%a%w*) (%a%w*) (%d+) (%d+) ?(%d*)$")
if not button then error("Expected button label offset width [mode]") end
local inline=local_functions.Inline
local code=inline("LibraryTabButton;button="..button..";label="..string.format("%q",label)..";offset="..offset..";width="..width,headers,local_headers,global_functions,local_functions,env,returns,ast,index,script)
if mode~="" then
 code..="\n"..inline("LibraryTabClick;button="..button..";mode="..mode,headers,local_headers,global_functions,local_functions,env,returns,ast,index,script)
end
return code
]====]
--#def_func<LibraryTabColors>(value:string,headers:{[string]:string},local_headers:{[string]:string},global_functions,local_functions,env,returns,ast,index,script)
--[====[
local inline=local_functions.Inline
local output={}
for button in string.gmatch(value,"%a%w*") do
 output[#output+1]=inline("LibraryTabColor;button="..button,headers,local_headers,global_functions,local_functions,env,returns,ast,index,script)
end
return table.concat(output,"\n")
]====]

do
	local tabBar=Instance.new("ScrollingFrame")
	tabBar.Active=true
	tabBar.BackgroundTransparency=1
	tabBar.BorderSizePixel=0
	tabBar.Position=UDim2.fromOffset(0,50)
	tabBar.Size=UDim2.new(1,0,0,30)
	tabBar.AutomaticCanvasSize=Enum.AutomaticSize.X
	tabBar.CanvasSize=UDim2.new()
	tabBar.ScrollingDirection=Enum.ScrollingDirection.X
	tabBar.ScrollBarThickness=4
	tabBar.ScrollBarImageColor3=BrightText
	tabBar.Parent=TopBarContent
	local row=Instance.new("Frame")
	row.BackgroundTransparency=1
	row.Size=UDim2.new(1,0,0,30)
	local constraint=Instance.new("UISizeConstraint")
	constraint.MinSize=Vector2.new(550,30)
	constraint.Parent=row
	row.Parent=tabBar
	--#func<LibraryTab>(headersTab Headers 0 100 0)
	local headersTab=Instance.new("TextButton") do
	 headersTab.Text="Headers"
	 headersTab.Position=UDim2.new(0/550,0,0,0)
	 headersTab.Size=UDim2.new(100/550,0,0,30)
	 headersTab.FontFace=Font_
	 headersTab.TextSize=20
	 headersTab.BackgroundTransparency=0.15
	 headersTab.TextColor3=BrightText
	 headersTab.BackgroundColor3=Tab
	 headersTab.BorderColor3=BorderColor
	 headersTab.Parent=row
	end
	Connect(headersTab.MouseButton1Click,function():()
	 LibraryMode=0
	 if SelectedHeader then SelectedHeader.BackgroundColor3=Tab end
	 SelectedHeader=nil
	 SelectedHeader_string=nil
	 RefreshLibrary()
	end)
	--\func

	--#func<LibraryTab>(functionsTab Functions 100 110 1)
	local functionsTab=Instance.new("TextButton") do
	 functionsTab.Text="Functions"
	 functionsTab.Position=UDim2.new(100/550,0,0,0)
	 functionsTab.Size=UDim2.new(110/550,0,0,30)
	 functionsTab.FontFace=Font_
	 functionsTab.TextSize=20
	 functionsTab.BackgroundTransparency=0.15
	 functionsTab.TextColor3=BrightText
	 functionsTab.BackgroundColor3=Tab
	 functionsTab.BorderColor3=BorderColor
	 functionsTab.Parent=row
	end
	Connect(functionsTab.MouseButton1Click,function():()
	 LibraryMode=1
	 if SelectedHeader then SelectedHeader.BackgroundColor3=Tab end
	 SelectedHeader=nil
	 SelectedHeader_string=nil
	 RefreshLibrary()
	end)
	--\func

	--#func<LibraryTab>(autoCompletersTab AutoCompleters 210 170 2)
	local autoCompletersTab=Instance.new("TextButton") do
	 autoCompletersTab.Text="AutoCompleters"
	 autoCompletersTab.Position=UDim2.new(210/550,0,0,0)
	 autoCompletersTab.Size=UDim2.new(170/550,0,0,30)
	 autoCompletersTab.FontFace=Font_
	 autoCompletersTab.TextSize=20
	 autoCompletersTab.BackgroundTransparency=0.15
	 autoCompletersTab.TextColor3=BrightText
	 autoCompletersTab.BackgroundColor3=Tab
	 autoCompletersTab.BorderColor3=BorderColor
	 autoCompletersTab.Parent=row
	end
	Connect(autoCompletersTab.MouseButton1Click,function():()
	 LibraryMode=2
	 if SelectedHeader then SelectedHeader.BackgroundColor3=Tab end
	 SelectedHeader=nil
	 SelectedHeader_string=nil
	 RefreshLibrary()
	end)
	--\func

	--#func<LibraryTab>(lintersTab Linters 380 90 3)
	local lintersTab=Instance.new("TextButton") do
	 lintersTab.Text="Linters"
	 lintersTab.Position=UDim2.new(380/550,0,0,0)
	 lintersTab.Size=UDim2.new(90/550,0,0,30)
	 lintersTab.FontFace=Font_
	 lintersTab.TextSize=20
	 lintersTab.BackgroundTransparency=0.15
	 lintersTab.TextColor3=BrightText
	 lintersTab.BackgroundColor3=Tab
	 lintersTab.BorderColor3=BorderColor
	 lintersTab.Parent=row
	end
	Connect(lintersTab.MouseButton1Click,function():()
	 LibraryMode=3
	 if SelectedHeader then SelectedHeader.BackgroundColor3=Tab end
	 SelectedHeader=nil
	 SelectedHeader_string=nil
	 RefreshLibrary()
	end)
	--\func

	--#func<LibraryTab>(help Syntax 470 80)
	local help=Instance.new("TextButton") do
	 help.Text="Syntax"
	 help.Position=UDim2.new(470/550,0,0,0)
	 help.Size=UDim2.new(80/550,0,0,30)
	 help.FontFace=Font_
	 help.TextSize=20
	 help.BackgroundTransparency=0.15
	 help.TextColor3=BrightText
	 help.BackgroundColor3=Tab
	 help.BorderColor3=BorderColor
	 help.Parent=row
	end
	--\func
	Connect(help.MouseButton1Click,function():()
		local window=CreateWindow("Include syntax")

		local text=Instance.new("TextLabel")
		text.BackgroundTransparency=1
		text.TextColor3=Color3_Black
		text.Font=Enum.Font.Code
		text.TextSize=14
		text.TextWrapped=true
		text.TextXAlignment=Enum.TextXAlignment.Left
		text.TextYAlignment=Enum.TextYAlignment.Top
		text.Position=UDim2.fromOffset(10,10)
		text.Text=[==[--#include<Header>
generated code
--\include
--[[#include<Header>]]code--[[\include]]

--#header<Header>
--[[local header content]]

--#def_func<Greet>(value, headers, local_headers, global_functions, local_functions, env, returns, ast, index, script)
--[[return (local_headers.Header or headers.Header or "Lol ")..value]]
--#func<Greet>(raw argument text)&<CompleteConfig>(Example)
generated code
--\func
--[[#func<Greet>(text)]]code--[[\func]]

Functions tab: New creates a global ModuleScript source returning a function.
View opens its source; Save copies selected code into the selected entry.
Local definitions override global entries. Run Sync to refresh generated code.
Names allow balanced angle pairs: --#header<S<S>4>.
Reference the complete name with --#include<S<S>4>.
Macros receive value, global headers, local headers, global functions, local functions, env, returns, ast, index, script.
Forward all ten arguments to delegates. script is the target LuaSourceContainer.
--#call<PublishHeader>(Name)
--[[#call<PublishHeader>(Name)]]
Calls run in source order. Only the second return supplies diagnostics. Guard side effects with returns.
script is the target LuaSourceContainer. --#call<Name>(value) runs without a closing marker or generated output.
Read the current token with buffer.readu8(ast,index). Treat the buffer as read-only.
returns is true when Sync applies the generated source, false for analysis only.
The env is rebuilt per pass; macro blocks execute in source order.
Macro arguments may span multiple lines, including inline comment variants.
Definitions may omit parameters and parentheses. Generated regions are not expanded.
Returning nil clears a macro's generated region. Macro code runs in Studio.
Complete include/func first, then choose a name to insert the block.
Empty (none) creates an unbound block; Sync preserves its contents.
--#header<Config>&<CompleteConfig>::<CheckConfig>
--[[editable config text]]
--#def_autocomplete<CompleteConfig>(value, written, position, global_completers, local_completers)
--[[local word=string.match(string.sub(written,1,position-1),"[%w_]*$") or "";return {{position-#word,position-1,value or "Example"}}]]
--#def_linter<CheckConfig>(text)
--[[return {{1,#text,Enum.Severity.Warning,"Check this config"}}]]
--#func<Greet>(editable argument)&<CompleteConfig>(Example)
generated code
--\func

Bindings follow the name in either order; &<> and ::<> disable them.
Func arguments accept a completer; macro second returns supply their lint rows.
Offsets are 1-based inclusive UTF8 bytes in the raw body or argument text.
Use end=start-1 for an insertion or point diagnostic.
Completion rows: {start,end,replacement,optionalLabel}.
Lint rows: {start,end,Enum.Severity,optionalMessage}.
Completers receive their own config value, the edited text, insertion position,
global completers and local completers. Both namespaces contain callables.
Syntax: --#func<Name>(value)&<Completer>(config). Each () is optional; absent means nil.
Linters receive raw text. Return nil or an empty array for no results.
Macro diagnostic offsets refer to its input argument, not generated code.
Local providers override global providers of the same kind.
AutoCompleters and Linters tabs edit global function-returning module sources.
Local function/provider modules compile with --!optimize 2; globals run verbatim.
All four library kinds have separate JSON fields and binary opcodes.
Sync paths: workspace or ServerScriptService; separate roots with commas/semicolons.
An empty path syncs the whole game.
Binary exports and plugin settings use Base64-wrapped compressed libraries.
Import binary or JSON files with Browse; use the script editor for pasted data.
Merge preserves the current Sync path. Replace applies the imported path.
Paste opens a temporary script; valid pasted data imports on document change.
Base64 and JSON libraries are detected automatically for scripts and files.]==]
		local height=GetTextSize(TextService,text.Text,14,Enum.Font.Code,Vector2.new(400,math.huge)).Y
		text.Size=UDim2.fromOffset(400,height)
		text.Parent=window
		window.Size=UDim2.new(1,0,0,height+20)
	end)
	local Theme=function(_theme:StudioTheme):()
		tabBar.ScrollBarImageColor3=BrightText
		--#func<LibraryTabColors>(headersTab functionsTab autoCompletersTab lintersTab help)
		headersTab.TextColor3=BrightText
		headersTab.BackgroundColor3=Tab
		headersTab.BorderColor3=BorderColor
		functionsTab.TextColor3=BrightText
		functionsTab.BackgroundColor3=Tab
		functionsTab.BorderColor3=BorderColor
		autoCompletersTab.TextColor3=BrightText
		autoCompletersTab.BackgroundColor3=Tab
		autoCompletersTab.BorderColor3=BorderColor
		lintersTab.TextColor3=BrightText
		lintersTab.BackgroundColor3=Tab
		lintersTab.BorderColor3=BorderColor
		help.TextColor3=BrightText
		help.BackgroundColor3=Tab
		help.BorderColor3=BorderColor
		--\func
	end
	table.insert(ThemeCallbacks,Theme)
	Once(tabBar.Destroying,function():()
		local index=table.find(ThemeCallbacks,Theme)
		if index then table.remove(ThemeCallbacks,index) end
	end)
end

local RegisterHeader = function(Name:string,Code:string,isFunction:(boolean|number)?):()
	local kind=if type(isFunction)=="number" then isFunction elseif isFunction then 2 else 1
	local Header = Instance.new("ImageButton") do
		Header.BackgroundColor3=Tab
		Header.BorderColor3=BorderColor
		Header.BorderMode=Enum.BorderMode.Middle
		Header.Size=UDim2_new1_i14_0_50
	end
	Connect(Header.MouseButton1Click,function():()
		local _SelectedHeader = SelectedHeader
		if _SelectedHeader==Header then return end
		if _SelectedHeader then
			_SelectedHeader.BackgroundColor3=Tab
		end
		Header.BackgroundColor3=SelectionColor
		SelectedHeader=Header
		SelectedHeader_string=Name
	end)
	--[Children] {
	local HeaderName = Instance.new("TextLabel") do
		HeaderName.BackgroundTransparency=1
		HeaderName.FontFace=Font_
		HeaderName.Position=UDim2_fromOffset_10_0
		HeaderName.Size=UDim2_new1_i10_1_0
		HeaderName.TextColor3=BrightText
		BrightText_Header_Labels[Header]=HeaderName
		HeaderName.TextSize=50
		HeaderName.Text=Name
		HeaderName.TextTruncate=Enum.TextTruncate.SplitWord
		HeaderName.TextXAlignment=Enum.TextXAlignment.Left
		HeaderName.Parent=Header
	end
	local rows=LibraryRows[kind]
	local lower=LibraryLower[kind]
	local codes=LibrarySources[kind]
	lower[string.lower(Name)]=Name
	rows[Name]=Header
	codes[Name]=Code
	LibraryCount[kind]+=1
	local notify=LibraryChanged;if notify then notify() end

	Header.Visible=kind==LibraryMode+1
	Header.Parent=Headers_List
end

do
	local buff=LoadedYSHD
	--#func<LoadYSHDEntries>(startup)
	local ptr=4
	local length=buffer.len(buff)
	while ptr<length do
		local opcode=buffer.readu8(buff,ptr)
		local family=bit32.rshift(opcode,5)
		ptr+=1
		local size:number
		if family<4 then size=bit32.lshift(1,family)
		elseif family==7 then size=0
		elseif family==4 then size=buffer.readu8(buff,ptr);ptr+=1
		elseif family==5 then size=buffer.readu16(buff,ptr);ptr+=2
		else size=buffer.readu32(buff,ptr);ptr+=4 end
		local ending=ptr+size
		local first=ptr
		ptr=ending
		if opcode<0xC1 or opcode>0xC4 then continue end
		local kind=opcode-0xC0
		local nameLength=buffer.readu8(buff,first)
		local name=buffer.readstring(buff,first+1,nameLength)
		RegisterHeader(name,buffer.readstring(buff,first+1+nameLength,ending-first-1-nameLength),kind)
	end
	--\func
end
if not LibraryLower[1]["includeapi"] then RegisterHeader("IncludeAPI",--[[#func<BuildDefaultYSHD>(api)]]buffer.readstring(DefaultYSHD,66,1299)--[[\func]]) end
RefreshLibrary()

--Headers_List

Connect(GetPropertyChangedSignal(SearchBar,"Text"),function():()
	SearchBar_Text=string.lower(SearchBar.Text)
	RefreshLibrary()
end)
local ViewLibrarySource = function():()
	local Name = SelectedHeader_string
	if not Name then
		local Window,Bar = CreateWindow("View")
		local Ok = CreateWarningWindow(Window,"No target is selected!","rbxassetid://101266206703626")
		--}
		Once(Ok.MouseButton1Click,function():()
			PlaySound("rbxassetid://135757009748193",1)
			Destroy(Bar)
		end)
		PlaySound("rbxassetid://134189051248016",2)
		task.delay(5,Destroy,Bar)
		return
	end
	local views=LibraryEditors[LibraryMode+1]
	local codes=LibrarySources[LibraryMode+1]
	local script = views[Name]
	if not script then
		script = Instance.new("Script")
		script.Archivable=false
		script.RunContext=Enum.RunContext.Plugin
		script.Enabled=false
		script.Name=(if LibraryMode==0 then "@header/" elseif LibraryMode==1 then "@func/" elseif LibraryMode==2 then "@autocomplete/" else "@linter/")..Name
		script.Parent=game
		Once(GetPropertyChangedSignal(script,"Parent"),function():()
			LibraryViews[script::LuaSourceContainer]=nil
			views[Name]=nil
		end)
		views[Name]=script
		LibraryViews[script]=true
	end
	UpdateSourceAsync(ScriptEditorService,script,function():string
		return codes[Name]
	end)
	OpenScriptDocumentAsync(ScriptEditorService,script)
end
Connect(ViewHeader.MouseButton1Click,ViewLibrarySource)
local CreateEntryWindow = function():()

	local Connect = Connect
	local creatingKind=LibraryMode+1
	local Window,Bar = CreateWindow("Create "..(if creatingKind==1 then "Headers" elseif creatingKind==2 then "Functions" elseif creatingKind==3 then "AutoCompleters" else "Linters"))

	local Ok = Instance.new("TextButton") do
		Ok.AnchorPoint=Vector2_Half_One
		Ok.BackgroundColor3=Color3_White
		Ok.BorderSizePixel=0
		Ok.FontFace=Font_
		Ok.Position=Ok_Pos
		Ok.Size=Ok_Size
		Ok.Text="Ok"
		Ok.TextColor3=Color3_Black
		Ok.TextSize=50
		Ok.ZIndex=10
	end
	--[Children] {
	do--Visual instances
		local temp3 = Instance.new("UIGradient") do
			temp3.Color=Window_Gradient
			temp3.Rotation=-90
			temp3.Parent=Ok
		end
		temp3 = Instance.new("UIStroke"); do
			temp3.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
			temp3.BorderOffset=UDim_new_0_2
			temp3.Transparency=0.9
			temp3.ZIndex=9
			temp3.Parent=Ok
		end
		temp3 = Instance.new("UIStroke"); do
			temp3.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
			temp3.BorderOffset=UDim_new_0_1
			temp3.Transparency=0.75
			temp3.ZIndex=9
			temp3.Parent=Ok
		end
		temp3 = Instance.new("UIStroke"); do
			temp3.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
			temp3.Transparency=0.5
			temp3.ZIndex=9
			temp3.Parent=Ok
		end
		temp3 = Instance.new("UIStroke"); do
			temp3.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
			temp3.BorderOffset=UDim_new_0_3
			temp3.Transparency=0.95
			temp3.ZIndex=9
			temp3.Parent=Ok
		end
	end
	local InputField = Instance.new("TextBox") do
		InputField.AnchorPoint=Vector2_Half_Zero
		InputField.BackgroundColor3=Color3_White
		InputField.BorderSizePixel=0
		InputField.FontFace=Font_
		InputField.PlaceholderText="Type Name here"
		InputField.Position=AreYouSure_Pos
		InputField.Size=UDim2_07__0544
		InputField.Text=""
		InputField.TextColor3=Color3_Black
		InputField.TextSize=40
		InputField.ClipsDescendants=true
		InputField.ClearTextOnFocus=false
		InputField.ZIndex=10
	end
	do--Visual instances
		local temp3 = Instance.new("UIGradient") do
			temp3.Color=Window_Gradient
			temp3.Rotation=-90
			temp3.Parent=InputField
		end
		temp3 = Instance.new("UIStroke"); do
			temp3.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
			temp3.BorderOffset=UDim_new_0_2
			temp3.Transparency=0.9
			temp3.ZIndex=9
			temp3.Parent=InputField
		end
		temp3 = Instance.new("UIStroke"); do
			temp3.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
			temp3.BorderOffset=UDim_new_0_1
			temp3.Transparency=0.75
			temp3.ZIndex=9
			temp3.Parent=InputField
		end
		temp3 = Instance.new("UIStroke"); do
			temp3.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
			temp3.Transparency=0.5
			temp3.ZIndex=9
			temp3.Parent=InputField
		end
		temp3 = Instance.new("UIStroke"); do
			temp3.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
			temp3.BorderOffset=UDim_new_0_3
			temp3.Transparency=0.95
			temp3.ZIndex=9
			temp3.Parent=InputField
		end
	end


	Connect(Ok.MouseButton1Click,function():()

		local text = InputField.Text
		local limit=255
		if #text>limit then text=string.sub(text,1,(utf8.offset(text,0,limit+1)::number)-1) end
		if string.find(text,"[\r\n]") or string.find(text,"[<>]") and not string.find("<"..text..">","^%b<>$") then warn("[Include] Name brackets must be balanced");return end
		if text=="" then warn("[Include] Enter a name");return end
		if LibraryLower[creatingKind][string.lower(text)] then
			warn("[Include]: This name already exists!")
			local _Window,_Bar = CreateWindow("Duplicate Name Error")
			local _Ok = CreateWarningWindow(_Window,"The current key: \""..text.."\" already exists!","rbxassetid://101266206703626")
			Once(_Ok.MouseButton1Click,function():()
				Destroy(_Bar)
			end)
			PlaySound("rbxassetid://134189051248016",2)
			task.delay(5,Destroy,_Bar)
			return
		end
		RegisterHeader(text,if creatingKind==1 then "" elseif creatingKind==2 then "--!strict\n--!optimize 2\ntype Lint={number|Enum.Severity|string}\ntype Macro=(string?,{[string]:string},{[string]:string},{[string]:Macro},{[string]:Macro},{[string]:unknown},boolean,buffer,number,LuaSourceContainer?)->(string?,{Lint}?)\nreturn function(value:string?,headers:{[string]:string},local_headers:{[string]:string},global_functions:{[string]:Macro},local_functions:{[string]:Macro},env:{[string]:unknown},returns:boolean,ast:buffer,index:number,script:LuaSourceContainer?):(string?,{Lint}?)\n\treturn \"Lol \"..(value or \"\"),nil\nend" elseif creatingKind==3 then "--!strict\n--!optimize 2\ntype Completion={number|string}\ntype Completer=(string?,string,number,{[string]:Completer},{[string]:Completer})->{Completion}?\nreturn function(value:string?,written:string,position:number,global_completers:{[string]:Completer},local_completers:{[string]:Completer}):{Completion}?\n\tlocal word=string.match(string.sub(written,1,position-1),\"[%w_]*$\") or \"\"\n\treturn {{position-#word,position-1,value or \"Example\"}}\nend" else "--!strict\n--!optimize 2\ntype Lint={number|Enum.Severity|string}\nreturn function(text:string):{Lint}?\n\treturn nil\nend",creatingKind)
		LibraryMode=creatingKind-1
		SelectedHeader_string=text
		if SelectedHeader then SelectedHeader.BackgroundColor3=Tab end
		local row=LibraryRows[creatingKind][text]
		SelectedHeader=row
		row.BackgroundColor3=SelectionColor
		RefreshLibrary()
		Destroy(Bar)
		ViewLibrarySource()
	end)

	Ok.Parent=Window
	InputField.Parent=Window
	RefreshLibrary()
end
Connect(NewHeader.MouseButton1Click,CreateEntryWindow)


Connect(DeleteHeader.MouseButton1Click,function():()
	local Name = SelectedHeader_string
	if not Name then
		local Window,Bar = CreateWindow("Deletion Request")
		local Ok = CreateWarningWindow(Window,"No target is selected!","rbxassetid://101266206703626")
		--}
		Once(Ok.MouseButton1Click,function():()
			PlaySound("rbxassetid://135757009748193",1)
			Destroy(Bar)
		end)
		PlaySound("rbxassetid://134189051248016",2)
		task.delay(5,Destroy,Bar)
		return
	end


	local mode=LibraryMode
	local Window,Bar = CreateWindow("Deletion Request")

	local Ok = CreateWarningWindow(Window,"Are you sure want to permanently delete \""..Name.."\"?","rbxassetid://101266206703626")

	--}
	Once(Ok.MouseButton1Click,function():()
		if Name~=SelectedHeader_string or mode~=LibraryMode then Destroy(Bar);return end
		PlaySound("rbxassetid://135757009748193",1)
		local _SelectedHeader = SelectedHeader
		if not _SelectedHeader then return end
		Destroy(Bar)
		Destroy(_SelectedHeader)
		SelectedHeader=nil
		SelectedHeader_string=nil
		local rows=LibraryRows[mode+1]
		local lower=LibraryLower[mode+1]
		local codes=LibrarySources[mode+1]
		local views=LibraryEditors[mode+1]
		lower[string.lower(Name)]=nil
		codes[Name]=nil
		local notify=LibraryChanged;if notify then notify() end
		if mode==1 then
			MacroCache[Name]=nil

		end
		rows[Name]=nil
		BrightText_Header_Labels[_SelectedHeader]=nil
		LibraryCount[mode+1]-=1
		local view=views[Name]
		if view then Destroy(view) end
		RefreshLibrary()
	end)
	RefreshLibrary()
end)

Connect(SaveHeader.MouseButton1Click,function():()
	local Name = SelectedHeader_string
	if not Name then
		local Window,Bar = CreateWindow("Save Attempt")
		local Ok = CreateWarningWindow(Window,"No target is selected!","rbxassetid://101266206703626")
		--}
		Once(Ok.MouseButton1Click,function():()
			PlaySound("rbxassetid://135757009748193",1)
			Destroy(Bar)
		end)
		PlaySound("rbxassetid://134189051248016",2)
		task.delay(5,Destroy,Bar)
		return
	end
	local destination=LibrarySources[LibraryMode+1]
	local views=LibraryEditors[LibraryMode+1]
	local script_open = StudioService.ActiveScript::LuaSourceContainer?
	if script_open then
		local document = FindScriptDocument(ScriptEditorService,script_open)
		if document then
			local text = GetSelectedText(document)
			if text=="" and views[Name]==script_open then text=GetEditorSource(ScriptEditorService,script_open) end
			destination[Name]=text
			local notify=LibraryChanged;if notify then notify() end
			return
		end
	end
	for i,v in Get_Selection(Selection) do
		if not IsA(v,"LuaSourceContainer") then continue end
		destination[Name]=GetEditorSource(ScriptEditorService,v::LuaSourceContainer)
		local notify=LibraryChanged;if notify then notify() end
		return
	end
	warn("[Include]: Please select code snippet first.")
end)



local ParseJSONLibrary=function(input:string):(JSON_Export,number?)
	local decoded:JSON_Export=JSONDecode(HttpService,input)
	if type(decoded)~="table" or decoded.Partial~=nil and type(decoded.Partial)~="boolean" then error("Invalid library settings",0) end
	local mask=0
	if decoded.SaveDelay~=nil then
		if type(decoded.SaveDelay)~="number" or decoded.SaveDelay<1 or decoded.SaveDelay>256 or decoded.SaveDelay%1~=0 then error("SaveDelay must be 1..256",0) end
		mask+=1
	end
	if decoded.AutoSave~=nil then
		if type(decoded.AutoSave)~="boolean" then error("Invalid AutoSave",0) end
		mask+=2
	end
	if decoded.Analysis~=nil then
		if type(decoded.Analysis)~="boolean" then error("Invalid Analysis",0) end
		mask+=4
	end
	if decoded.VolumeEnabled~=nil then
		if type(decoded.VolumeEnabled)~="boolean" then error("Invalid VolumeEnabled",0) end
		mask+=8
	end
	if decoded.SoundVolumeMult~=nil then
		if type(decoded.SoundVolumeMult)~="number" or not (decoded.SoundVolumeMult>=0 and decoded.SoundVolumeMult<=1) then error("Invalid volume",0) end
		mask+=16
	end
	local path=decoded.Path
	if path~=nil then
		if type(path)~="string" or #path>255 or not utf8.len(path) then error("Invalid export path",0) end
		mask+=32
	end
	for section=1,4 do
		local entries=if section==1 then decoded.Headers elseif section==2 then decoded.Functions elseif section==3 then decoded.AutoCompleters else decoded.Linters
		if entries==nil then continue end
		if type(entries)~="table" then error("Invalid library section",0) end
		mask+=bit32.lshift(32,section)
		for i,entry in entries do
			if type(i)~="number" or i<1 or i>#entries or i%1~=0 then error("Expected an entry array",0) end
			if type(entry)~="table" or type(entry.Title)~="string" or #entry.Title==0 or #entry.Title>255 or not utf8.len(entry.Title) or string.find(entry.Title,"[\r\n]") or string.find(entry.Title,"[<>]") and not string.find("<"..entry.Title..">","^%b<>$") or type(entry.Code)~="string" or not utf8.len(entry.Code) then error("Invalid library entry",0) end
		end
	end
	if mask==0 then error("Empty library",0) end
	return decoded,if mask==1023 and not decoded.Partial then nil else mask
end
local EncodeTransfer=function(decoded:JSON_Export,mask:number?,level:number?):string
	local hasFlags=not mask or bit32.btest(mask,14)
	local size=if mask then 7 else 4
	if decoded.SaveDelay~=nil then size+=2 end
	if hasFlags then size+=2 end
	if decoded.SoundVolumeMult~=nil then size+=2 end
	if decoded.Path~=nil then size+=2+#decoded.Path end
	for kind=1,4 do
		local entries=if kind==1 then decoded.Headers elseif kind==2 then decoded.Functions elseif kind==3 then decoded.AutoCompleters else decoded.Linters
		if entries then for _,entry in entries do size+=6+#entry.Title+#entry.Code end end
	end
	local buff=buffer.create(size)
	buffer.writeu32(buff,0,0x44485359)
	local ptr=4
	if mask then
		buffer.writeu8(buff,ptr,0x21);buffer.writeu16(buff,ptr+1,mask);ptr+=3
	end
	if decoded.SaveDelay~=nil then buffer.writeu8(buff,ptr,1);buffer.writeu8(buff,ptr+1,decoded.SaveDelay-1);ptr+=2 end
	if hasFlags then
		buffer.writeu8(buff,ptr,2)
		buffer.writeu8(buff,ptr+1,(if decoded.AutoSave then 1 else 0)+(if decoded.Analysis then 2 else 0)+(if decoded.VolumeEnabled then 4 else 0))
		ptr+=2
	end
	if decoded.SoundVolumeMult~=nil then buffer.writeu8(buff,ptr,3);buffer.writeu8(buff,ptr+1,math.round(decoded.SoundVolumeMult*255));ptr+=2 end
	if decoded.Path~=nil then
		buffer.writeu8(buff,ptr,0x81);buffer.writeu8(buff,ptr+1,#decoded.Path)
		buffer.writestring(buff,ptr+2,decoded.Path);ptr+=2+#decoded.Path
	end
	for kind=1,4 do
		local entries=if kind==1 then decoded.Headers elseif kind==2 then decoded.Functions elseif kind==3 then decoded.AutoCompleters else decoded.Linters
		if not entries then continue end
		for _,entry in entries do
			local name,code=entry.Title,entry.Code
			buffer.writeu8(buff,ptr,0xC0+kind)
			buffer.writeu32(buff,ptr+1,1+#name+#code)
			buffer.writeu8(buff,ptr+5,#name)
			buffer.writestring(buff,ptr+6,name)
			buffer.writestring(buff,ptr+6+#name,code)
			ptr+=6+#name+#code
		end
	end
	return buffer.tostring(Base64Encode(EncodingService,CompressBuffer(EncodingService,buff,Enum.CompressionAlgorithm.Zstd,level or 22)))
end
local YSHDToJSON=function(data:string):string
	local buff,delay,flags,volume,path,mask=ReadBinaryLibrary((string.gsub(data,"%s","")),true)
	local sections={{},{},{},{}}::{{LibraryEntry}}
	local ptr=4
	while ptr<buffer.len(buff) do
		--#include<ReadYSHDOperand>
		local opcode=buffer.readu8(buff,ptr)
		local family=bit32.rshift(opcode,5)
		ptr+=1
		local size:number
		if family<4 then size=bit32.lshift(1,family)
		elseif family==7 then size=0
		elseif family==4 then size=buffer.readu8(buff,ptr);ptr+=1
		elseif family==5 then size=buffer.readu16(buff,ptr);ptr+=2
		else size=buffer.readu32(buff,ptr);ptr+=4 end
		local ending=ptr+size
		--\include
		if opcode>=0xC1 and opcode<=0xC4 then
			local nameLength=buffer.readu8(buff,ptr)
			table.insert(sections[opcode-0xC0],{Title=buffer.readstring(buff,ptr+1,nameLength),Code=buffer.readstring(buff,ptr+1+nameLength,size-1-nameLength)})
		end
		ptr=ending
	end
	local fields=mask or 1023
	return JSONEncode(HttpService,{
		Partial=if mask then true else nil,
		SaveDelay=if bit32.btest(fields,1) then delay else nil,
		AutoSave=if bit32.btest(fields,2) then bit32.btest(flags,1) else nil,
		Analysis=if bit32.btest(fields,4) then bit32.btest(flags,2) else nil,
		VolumeEnabled=if bit32.btest(fields,8) then bit32.btest(flags,4) else nil,
		SoundVolumeMult=if bit32.btest(fields,16) then volume else nil,
		Path=if bit32.btest(fields,32) then path else nil,
		Headers=if bit32.btest(fields,64) then sections[1] else nil,
		Functions=if bit32.btest(fields,128) then sections[2] else nil,
		AutoCompleters=if bit32.btest(fields,256) then sections[3] else nil,
		Linters=if bit32.btest(fields,512) then sections[4] else nil
	})
end

local SerializeLibrary = function():buffer
	local length=12+#Path_String
	for section=1,4 do
		for name,code in LibrarySources[section] do length+=6+#name+#code end
	end
	local buff=buffer.create(length)
	buffer.writeu32(buff,0,0x44485359)--YSHD
	buffer.writeu8(buff,4,1)--Save delay: fixed u8
	buffer.writeu8(buff,5,SaveDelay-1)
	buffer.writeu8(buff,6,2)--Flags: fixed u8
	local pack=if AutoSave then 1 else 0
	if ScriptAnalisis_bool then pack=bit32.bor(pack,2) end
	if VolumeEnabled then pack=bit32.bor(pack,4) end
	buffer.writeu8(buff,7,pack)
	buffer.writeu8(buff,8,3)--Volume: fixed u8
	buffer.writeu8(buff,9,SoundVolumeMult*255)
	buffer.writeu8(buff,10,0x81)--Path: dynamic, u8 length
	buffer.writeu8(buff,11,#Path_String)
	buffer.writestring(buff,12,Path_String)
	local ptr=12+#Path_String
	for section=1,4 do
		for name,code in LibrarySources[section] do
			local nameLength,codeLength=#name,#code
			buffer.writeu8(buff,ptr,0xC0+section)--Header=0xC1; function=0xC2; dynamic u32 length
			buffer.writeu32(buff,ptr+1,1+nameLength+codeLength)
			buffer.writeu8(buff,ptr+5,nameLength)
			buffer.writestring(buff,ptr+6,name)
			buffer.writestring(buff,ptr+6+nameLength,code)
			ptr+=6+nameLength+codeLength
		end
	end
	return buff
end


local ExportScript:LuaSourceContainer?=nil
type LibraryPick={{[string]:boolean}}
local ExportLibrary:(boolean,boolean,number?,boolean?,LibraryPick?,number?)->string
--Shared controls for the two transfer windows. Reuse toolbar images and Studio theme colors.
local TransferButton=function(parent:GuiObject,label:string,x:number,y:number,width:number,icon:string?):(TextButton,ImageLabel?)
	local button=Instance.new("TextButton")
	button.BorderSizePixel=0
	button.Position=UDim2.fromOffset(x,y)
	button.Size=UDim2.fromOffset(width,29)
	button.FontFace=Font_
	button.TextSize=16
	button.TextColor3=BrightText
	button.BackgroundColor3=Tab
	button.Text=label
	button.TextTruncate=Enum.TextTruncate.AtEnd
	button.ZIndex=10
	local image:ImageLabel?=nil
	if icon then
		button.TextSize=14
		local padding=Instance.new("UIPadding")
		padding.PaddingLeft=UDim.new(0,24)
		padding.Parent=button
		image=Instance.new("ImageLabel")
		image.Size=UDim2.fromOffset(21,21)
		image.Position=UDim2.fromOffset(-21,4)
		image.BackgroundTransparency=1
		image.Image=icon
		image.ZIndex=11
		image.Parent=button
	end
	button.Parent=parent
	return button,image
end
Connect(Export.MouseButton1Click,function():()
	PlaySound("rbxassetid://103866342467024",2)
	local Window,Bar=CreateWindow("Include: Export Data")
	Window.Size=UDim2.fromOffset(420,362)
	local binary,selectEditor,partial=true,false,false
	local picks:LibraryPick={{},{},{},{}}
	local mask=0
	local section=1
	local format=TransferButton(Window,"YSHD",8,8,93)
	local scope=TransferButton(Window,"Export all",105,8,146)
	local selectButton,selectImage=TransferButton(Window,"Select Script: Off",255,8,157,"rbxassetid://78966475852487")
	local tabs={}::{TextButton}
	local filter=Instance.new("TextBox")
	filter.BackgroundColor3=BorderColor
	filter.TextColor3=BrightText
	filter.FontFace=Font_
	filter.TextSize=16
	filter.Text=""
	filter.PlaceholderText="Search entries"
	filter.ClearTextOnFocus=false
	filter.Size=UDim2.fromOffset(237,29)
	filter.Position=UDim2.fromOffset(8,78)
	filter.BorderSizePixel=0
	filter.ZIndex=10
	filter.Parent=Window
	local all=TransferButton(Window,"All",249,78,78)
	local none=TransferButton(Window,"None",331,78,81)
	local list=Instance.new("ScrollingFrame")
	list.BackgroundColor3=BorderColor
	list.Size=UDim2.fromOffset(404,165)
	list.Position=UDim2.fromOffset(8,113)
	list.BorderSizePixel=0
	list.ScrollBarThickness=7
	list.ScrollingDirection=Enum.ScrollingDirection.Y
	list.ZIndex=10
	list.Parent=Window
	local status=Instance.new("TextLabel")
	status.TextXAlignment=Enum.TextXAlignment.Left
	status.TextSize=15
	status.FontFace=Font_
	status.TextColor3=BrightText
	status.BackgroundColor3=BorderColor
	status.Size=UDim2.fromOffset(404,31)
	status.Position=UDim2.fromOffset(8,283)
	status.ZIndex=10
	status.Parent=Window
	local level=Instance.new("TextBox")
	level.Size=UDim2.fromOffset(60,29)
	level.Position=UDim2.fromOffset(119,322)
	level.BackgroundColor3=BorderColor
	level.TextColor3=BrightText
	level.FontFace=Font_
	level.TextSize=16
	level.Text="22"
	level.ZIndex=10
	level.Parent=Window
	local codec=TransferButton(Window,"Zstd level",8,322,107)
	codec.Active=false
	local Ok=TransferButton(Window,"Export all",186,322,226,Export.Image)
	local settings={"Save delay","Auto-save","Script analysis","Sound enabled","Sound volume","Sync path"}
	local names={}::{string}
	local active={}::{TextButton}
	local function summary():()
		local count=0
		for category=1,4 do for _ in picks[category] do count+=1 end end
		local options=0
		for i=0,5 do if bit32.btest(mask,bit32.lshift(1,i)) then options+=1 end end
		status.Text=if partial then "  "..count.." selected entries    /    "..options.." settings    /    Merge" else "  Full library and all settings"
		Ok.Text=if partial then "Export selected" else "Export all"
		scope.Text=if partial then "Selected only" else "Entire library"
		scope.BackgroundColor3=if partial then SelectionColor else Tab
		for i,btn in tabs do btn.BackgroundColor3=if i==section then SelectionColor else Tab end
	end
	local function refresh():()
		for _,row in active do Destroy(row) end
		table.clear(active);table.clear(names)
		local query=string.lower(filter.Text)
		if section==5 then
			for _,name in settings do table.insert(names,name) end
		else
			for name in LibrarySources[section] do
				if query=="" or string.find(string.lower(name),query,1,true) then table.insert(names,name) end
			end
			table.sort(names)
		end
		for i,name in names do
			local selected=if section==5 then bit32.btest(mask,bit32.lshift(1,i-1)) else picks[section][name]
			local row=TransferButton(list,name,0,(i-1)*30,404-list.ScrollBarThickness)
			row.Text="";local caption=Instance.new("TextLabel")
			caption.BackgroundTransparency=1
			caption.Position=UDim2.fromOffset(32,0)
			caption.Size=UDim2.new(1,-32,1,0)
			caption.FontFace=row.FontFace
			caption.TextSize=row.TextSize
			caption.TextColor3=row.TextColor3
			caption.TextTruncate=Enum.TextTruncate.AtEnd
			caption.Text=name
			caption.ZIndex=row.ZIndex+1
			caption.Parent=row
			caption.TextXAlignment=Enum.TextXAlignment.Left
			local check=Instance.new("ImageLabel")
			check.BackgroundTransparency=1
			check.Position=UDim2.fromOffset(3,3)
			check.Size=UDim2.fromOffset(23,23)
			check.ZIndex=11
			check.Image=if selected then "rbxassetid://131950065573162" else "rbxassetid://78966475852487"
			check.Parent=row
			active[i]=row
			Connect(row.MouseButton1Click,function():()
				partial=true
				selected=not selected
				if section==5 then mask=bit32.bxor(mask,bit32.lshift(1,i-1))
				else picks[section][name]=if selected then true else nil end
				check.Image=if selected then "rbxassetid://131950065573162" else "rbxassetid://78966475852487"
				summary()
			end)
		end
		list.CanvasSize=UDim2.fromOffset(0,#names*30)
		list.CanvasPosition=Vector2.zero
		summary()
	end
	for i,title in {"Headers","Functions","Completers","Linters","Settings"} do
		local tab=TransferButton(Window,title,8+(i-1)*81,43,80)
		tabs[i]=tab
		Connect(tab.MouseButton1Click,function():()
			section=i;filter.Visible=i~=5;refresh()
		end)
	end
	Connect(GetPropertyChangedSignal(filter,"Text"),refresh)
	Connect(all.MouseButton1Click,function():()
		partial=true
		if section==5 then mask=63 else for _,name in names do picks[section][name]=true end end
		refresh()
	end)
	Connect(none.MouseButton1Click,function():()
		partial=true
		if section==5 then mask=0 else for _,name in names do picks[section][name]=nil end end
		refresh()
	end)
	Connect(format.MouseButton1Click,function():()
		binary=not binary;format.Text=if binary then "YSHD" else "JSON"
		level.Visible=binary;codec.Visible=binary
	end)
	Connect(scope.MouseButton1Click,function():() partial=not partial;summary() end)
	Connect(selectButton.MouseButton1Click,function():()
		selectEditor=not selectEditor
		local selectIcon=selectImage::ImageLabel
		selectButton.Text=if selectEditor then "Select Script: On" else "Select Script: Off"
		selectIcon.Image=if selectEditor then "rbxassetid://131950065573162" else "rbxassetid://78966475852487"
		selectButton.BackgroundColor3=if selectEditor then SelectionColor else Tab
	end)
	Connect(Ok.MouseButton1Click,function():()
		if partial and mask==0 and not next(picks[1]) and not next(picks[2]) and not next(picks[3]) and not next(picks[4]) then status.Text="  Select an entry or a setting first.";return end
		local compression=math.clamp(math.floor(tonumber(level.Text) or 22),1,22)
		Destroy(Bar)
		ExportLibrary(binary,selectEditor,compression,true,if partial then picks else nil,mask)
	end)
	refresh()
end)


local AllowedExtensions = {"yshd","lua","luau","txt","json"};
local GetBinaryContents:index<File,"GetBinaryContents">
GetBinaryContents = function(file:File):string
	local func = file.GetBinaryContents
	GetBinaryContents = func
	return func(file)
end;

--#def_func<Inline>(value:string,headers:{[string]:string},local_headers:{[string]:string},global_functions,local_functions,env,returns,ast,index,script)
--[====[
local title,arguments=string.match(value,"^([^;]+);?(.*)$")
local source=local_headers[title] or headers[title]
if not source then error("Inline header not found: "..title) end
local bindings={}::{[string]:string}
for key,expression in string.gmatch(arguments,"([%a_][%w_]*)=([^;]+)") do bindings[key]=expression end
local code=string.gsub(source,"@([%a_][%w_]*)@",function(key:string):string
 local expression=bindings[key]
 if not expression then error("Missing inline parameter: "..key) end
 return expression
end)
if string.find(code,"--[[",1,true) then
 return global_functions.struct(code,headers,local_headers,global_functions,local_functions,env,true,ast,index,script)
end
return code
]====]
--#header<ReadName>
--[====[local _,@first@=string.find(@source@,"^[ \t]*<",@offset@)
local @last@:number?=nil
if @first@ then
 local @first@Depth=1
 local @first@Cursor=@first@+1
 while true do
  local @first@Mark=string.find(@source@,"[<>\r\n]",@first@Cursor)
  if not @first@Mark then break end
  local @first@Byte=string.byte(@source@,@first@Mark)
  if @first@Byte==60 then @first@Depth+=1
  elseif @first@Byte==62 then
   @first@Depth-=1
   if @first@Depth==0 then @last@=@first@Mark;break end
  else break end
  @first@Cursor=@first@Mark+1
 end
end]====]

--INCLUDE TOKEN CORE BEGIN
type DocumentChanged = {{range:{start:{line:number,character:number},["end"]:{line:number,character:number}},text:string}}
type ScopeDefinitions = {[number]:string|number}
type Definitions = {[number]:string} --name at ordinal*2, content at ordinal*2+1
local EmptyDefinitions = table.freeze({})::Definitions

local GetText:index<ScriptDocument,"GetText">
GetText = function(document:ScriptDocument,a:number?,b:number?,c:number?,d:number?):string
	local method = document.GetText
	GetText=method
	return method(document,a,b,c,d)
end::typeof(GetText)

local GetLineCount:index<ScriptDocument,"GetLineCount">
GetLineCount = function(document:ScriptDocument):number
	local method=document.GetLineCount
	GetLineCount=method
	return method(document)
end::typeof(GetLineCount)

--[[
[U32 token count]
Repeat, 25 bytes:
 +0 U8  kind: 1 long string/comment, 2 double, 3 single, 4 interpolation,
             5 include, 6 header, 7 def_func/func (opening text distinguishes them)
 +1 U32 start_line
 +5 U32 open_char
 +9 U32 content_start_char
 +13 U32 end_line (0 = unterminated at EOF)
 +17 U32 content_end_char
 +21 U32 close_char

Positions are 1-based UTF-8 bytes; ends are exclusive. Long-comment open_char
includes '--'. For header/def_func, content_start_char is after the directive
on start_line; Definitions stores the actual following long-comment body.
Broken short strings stop at an unescaped newline, with equal content/close ends.
]]
--Read balanced opaque macro arguments, including multiline and quoted text.
local MacroArgumentEnd=function(source:string,opening:number,boundary:number?):number?
	local cursor,depth=opening+1,1
	while cursor<=#source do
		local p=string.find(source,"[()\"'`%[%]\n%-]",cursor)
		if not p or boundary and p>=boundary then return nil end
		local byte=string.byte(source,p)
		if byte==40 then depth+=1;cursor=p+1
		elseif byte==41 then depth-=1;if depth==0 then return p end;cursor=p+1
		elseif byte==34 or byte==39 or byte==96 then
			local quote=string.char(byte)
			cursor=p+1
			while true do
				local finish=string.find(source,"["..quote.."\\%]]",cursor)
				if not finish or boundary and finish>=boundary then return nil end
				cursor=finish+1
				if string.byte(source,finish)==byte then break end
				if string.byte(source,finish)==92 then cursor+=1 end
			end
		elseif byte==10 then
			if string.find(source,"^[ \t]*%-%-[#\\]",p+1) or string.find(source,"^[ \t]*%-%-%[=*%[[#\\]",p+1) then return nil end
			cursor=p+1
		else
			local comment=byte==45 and string.byte(source,p+1)==45
			local _,last,equals=string.find(source,"^%[(=*)%[",p+(if comment then 2 else 0))
			if last then
				local _,finish=string.find(source,"]"..(equals::string).."]",last+1,true)
				if not finish or boundary and finish>=boundary then return nil end
				cursor=finish+1
			elseif comment then cursor=string.find(source,"\n",p+2,true) or #source+1
			else cursor=p+1 end
		end
	end
	return nil
end
local ScanAST = function(source:string,parse_line:number,ptr:number):(buffer,Definitions,Definitions,boolean,boolean,ScopeDefinitions)
	local ast = buffer.create(104)
	local capacity = 104
	local count = 0
	local headers:Definitions = EmptyDefinitions
	local functions:Definitions = EmptyDefinitions
	local scopes:ScopeDefinitions = {}
	local active = 0
	local activeBody=0
	local lineStart = ptr
	local length = #source
	local complete = true

	while ptr<=length do
		local first = string.find(source,"[-[\"'`0-9\n]",ptr)
		if not first then break end
		ptr=first
		local byte = string.byte(source,ptr)
		if byte==10 then
			parse_line+=1
			ptr+=1
			lineStart=ptr
			continue
		end
		if byte>=48 and byte<=57 then
			--The sign in a numeric exponent belongs to the number, not '--'.
			local previous=string.byte(source,ptr-1)
			if previous and (previous==95 or previous>=48 and previous<=57 or previous>=65 and previous<=90 or previous>=97 and previous<=122) then
				local _,last=string.find(source,"^[%w_]*",ptr)
				ptr=(last::number)+1
			else
				local _,last=string.find(source,"^[%d%._]+",ptr)
				ptr=(last::number)+1
				local exponent=string.byte(source,ptr)
				if exponent==69 or exponent==101 then
					ptr+=1
					local sign=string.byte(source,ptr)
					if sign==43 or sign==45 then ptr+=1 end
				end
				local _,tail=string.find(source,"^[%w_]*",ptr)
				ptr=(tail::number)+1
			end
			continue
		end
		local open = ptr
		local openLine = parse_line
		local openChar = ptr-lineStart+1
		local content = ptr+1
		local finish = 0
		local closing = 0
		local kind = 0
		local name:string? = nil
		local parameter:string? = nil
		local parameterStart=0
		local argumentAnchor=0
		local parameterClosed=1
		local completer:string?=nil
		local completionValue:string?=nil
		local completionClosed=1
		local completionNameStart=0
		local linterNameStart=0
		local linter:string?=nil
		local bodyStart = 0
		local bodyEnd = 0
		local directive = ""
		local inline = false
		local markerEnd = 0
		local isClose = false
		local comment = byte==45 and string.byte(source,ptr+1)==45

		if comment then
			local markerStart = ptr+2
			local _,bracketEnd,equals = string.find(source,"^%[(=*)%[",markerStart)
			if bracketEnd then
				markerStart=bracketEnd+1
				inline=true
			end
			local sign = string.byte(source,markerStart)
			if sign==35 or sign==92 then
				local _,wordEnd,word = string.find(source,"^([%a_]+)",markerStart+1)
				if wordEnd then
					if word=="def" then word="def_func" end
					directive=word
					isClose=sign==92
					if isClose and (word=="include" or word=="func" or word=="copy" or word=="live") then
						markerEnd=wordEnd
					elseif sign==35 and (word=="include" or word=="header" or word=="def_func" or word=="func" or word=="call" or word=="def_autocomplete" or word=="def_linter" or word=="copy" or word=="live") then
						--#func<Inline>(ReadName;source=source;offset=wordEnd+1;first=nameStart;last=last)
						local _,nameStart=string.find(source,"^[ \t]*<",wordEnd+1)
						local last:number?=nil
						if nameStart then
						 local nameStartDepth=1
						 local nameStartCursor=nameStart+1
						 while true do
						  local nameStartMark=string.find(source,"[<>\r\n]",nameStartCursor)
						  if not nameStartMark then break end
						  local nameStartByte=string.byte(source,nameStartMark)
						  if nameStartByte==60 then nameStartDepth+=1
						  elseif nameStartByte==62 then
						   nameStartDepth-=1
						   if nameStartDepth==0 then last=nameStartMark;break end
						  else break end
						  nameStartCursor=nameStartMark+1
						 end
						end
						--\func
						if last and nameStart then
							local key=string.sub(source,nameStart+1,last-1)
							markerEnd=last
							name=key
							local inlineEnd=if inline then string.find(source,"]"..(equals::string).."]",last+1,true) else nil
							if word=="func" or word=="call" or word=="def_func" or word=="def_autocomplete" or word=="def_linter" then
								argumentAnchor=last+1
								local _,opening=string.find(source,"^[ 	]*%(",last+1)
								if opening then
									parameterStart=opening+1
									local ending=MacroArgumentEnd(source,opening,if word=="func" or word=="call" then inlineEnd else string.find(source,"\n",opening,true))
									if ending then markerEnd=ending;parameter=string.sub(source,parameterStart,ending-1)
									elseif word=="func" or word=="call" then
										markerEnd=(inlineEnd or string.find(source,"\n",opening,true) or length+1)-1
										parameter=string.sub(source,parameterStart,markerEnd);parameterClosed=0
									else markerEnd=0 end
								else parameter="" end
							end
							if markerEnd>0 and (word=="header" or word=="func" or word=="call" or word=="copy" or word=="live") and parameterClosed~=0 then
								while true do
									local _,prefixEnd,prefix=string.find(source,"^[ 	]*(&)",markerEnd+1)
									if not prefixEnd then _,prefixEnd,prefix=string.find(source,"^[ 	]*(::)",markerEnd+1) end
									if not prefixEnd then break end
									--#func<Inline>(ReadName;source=source;offset=prefixEnd+1;first=bindingStart;last=bindingEnd)
									local _,bindingStart=string.find(source,"^[ \t]*<",prefixEnd+1)
									local bindingEnd:number?=nil
									if bindingStart then
									 local bindingStartDepth=1
									 local bindingStartCursor=bindingStart+1
									 while true do
									  local bindingStartMark=string.find(source,"[<>\r\n]",bindingStartCursor)
									  if not bindingStartMark then break end
									  local bindingStartByte=string.byte(source,bindingStartMark)
									  if bindingStartByte==60 then bindingStartDepth+=1
									  elseif bindingStartByte==62 then
									   bindingStartDepth-=1
									   if bindingStartDepth==0 then bindingEnd=bindingStartMark;break end
									  else break end
									  bindingStartCursor=bindingStartMark+1
									 end
									end
									--\func
									if not bindingEnd or not bindingStart then break end
									local binding=string.sub(source,bindingStart+1,bindingEnd-1)
									markerEnd=bindingEnd
									if prefix=="&" then
										completer=binding;completionNameStart=bindingEnd-#(binding::string)
										local _,opening=string.find(source,"^[ 	]*%(",markerEnd+1)
										if opening then
											local ending=MacroArgumentEnd(source,opening,inlineEnd)
											if ending then completionValue=string.sub(source,opening+1,ending-1);markerEnd=ending
											else completionClosed=0;markerEnd=(inlineEnd or string.find(source,"\n",opening,true) or length+1)-1 end
										end
									elseif word=="header" or word=="copy" or word=="live" and name=="" then linter=binding;linterNameStart=bindingEnd-#(binding::string)
									else parameterClosed=-1;break end
								end
							end
						end
					end
				end
			end
			if markerEnd>0 then
				if inline then
					local ending = "]"..(equals::string).."]"
					if string.sub(source,markerEnd+1,markerEnd+#ending)==ending then
						markerEnd+=#ending
					else
						markerEnd=0
					end
				elseif isClose then
					local nextByte = string.byte(source,markerEnd+1)
					if nextByte and (nextByte==95 or nextByte>=48 and nextByte<=57 or nextByte>=65 and nextByte<=90 or nextByte>=97 and nextByte<=122) then markerEnd=0 end
				end
				if inline and (directive=="header" or directive=="def_func" or directive=="def_autocomplete" or directive=="def_linter") then markerEnd=0 end
			end
			if markerEnd>0 then
				if not isClose and active>0 then
					if buffer.readu32(ast,active+13)==0 then
						--Generated regions are flat; inner opening markers are content.
						ptr=if inline then markerEnd+1 else (string.find(source,"\n",markerEnd+1,true) or length+1)
						continue
					end
					active=0
				end
				kind=if directive=="include" then 5 elseif directive=="header" then 6 elseif directive=="def_autocomplete" then 8 elseif directive=="def_linter" then 9 elseif directive=="copy" then 10 elseif directive=="live" then 11 elseif directive=="call" then 12 else 7
				content=markerEnd+1
				if kind==12 then
					closing=content;finish=content
					ptr=if inline then content else (string.find(source,"\n",content,true) or length+1)
				elseif isClose then
					if active>0 and buffer.readu8(ast,active)==kind then
						--Keep the LAST matching closer before the next flat block.
						buffer.writeu32(ast,active+13,parse_line)
						buffer.writeu32(ast,active+17,openChar)
						buffer.writeu32(ast,active+21,content-lineStart+1)
						if kind>=10 then
							local ordinal=(active-4)//25+1
							local slot=ordinal*16
							local body=string.sub(source,activeBody,open-1)
							scopes[slot]=body
							if kind==10 then
								local key=scopes[slot+8]::string
								if key~="" then
									if headers==EmptyDefinitions then headers={} end
									headers[ordinal*2]=key
									headers[ordinal*2+1]=string.gsub(string.gsub(body,"^\r?\n",""),"\r?\n[ \t]*$","")
								end
							end
						end
						kind=0
					else
						finish=content
						closing=content
					end
					ptr=if inline then content else (string.find(source,"\n",content,true) or length+1)
				elseif directive=="include" or directive=="func" or directive=="copy" or directive=="live" then
					if inline then ptr=content
					else
						local newline=string.find(source,"\n",content,true) or length+1
						local closer=if content<newline then string.find(string.sub(source,content,newline-1),"%-%-\\"..directive.."%f[^%w_]") else nil
						ptr=if closer then content+closer-1 else newline
					end
				else
					--A definition owns only the immediately following long comment.
					local _,spaceEnd = string.find(source,"^%s*",content)
					local _,bodyOpenEnd,bodyEquals = string.find(source,"^%-%-%[(=*)%[",(spaceEnd::number)+1)
					if bodyOpenEnd then
						bodyStart=bodyOpenEnd+1
						local closeStart,closeEnd = string.find(source,"]"..(bodyEquals::string).."]",bodyStart,true)
						if closeStart then
							bodyEnd=closeStart
							closing=closeStart
							finish=(closeEnd::number)+1
							ptr=finish
						else ptr=length+1 end
					else
						ptr=string.find(source,"\n",content,true) or length+1
					end
				end
			elseif bracketEnd then
				kind=1
				content=bracketEnd+1
				local closeStart,closeEnd = string.find(source,"]"..(equals::string).."]",content,true)
				if closeStart then closing=closeStart;finish=(closeEnd::number)+1 end
				ptr=if finish>0 then finish else length+1
			else
				ptr=string.find(source,"\n",ptr+2,true) or length+1
				continue
			end
		elseif byte==91 then
			local _,last,equals = string.find(source,"^%[(=*)%[",ptr)
			if not last then ptr+=1;continue end
			kind=1
			content=last+1
			local closeStart,closeEnd = string.find(source,"]"..(equals::string).."]",content,true)
			if closeStart then closing=closeStart;finish=(closeEnd::number)+1 end
			ptr=if finish>0 then finish else length+1
		elseif byte==34 or byte==39 then
			kind=if byte==34 then 2 else 3
			local pattern = if byte==34 then "[\"\\\r\n]" else "['\\\r\n]"
			ptr+=1
			while ptr<=length do
				local nextPos = string.find(source,pattern,ptr)
				if not nextPos then ptr=length+1;break end
				if string.byte(source,nextPos)==byte then closing=nextPos;finish=nextPos+1;ptr=finish;break end
				local nextByte=string.byte(source,nextPos)
				if nextByte==10 or nextByte==13 then closing=nextPos;finish=nextPos;ptr=finish;break end
				ptr=nextPos+2
				if string.byte(source,nextPos+1)==122 then
					local _,last=string.find(source,"^%s*",ptr)
					ptr=(last::number)+1
				elseif string.byte(source,nextPos+1)==13 and string.byte(source,ptr)==10 then ptr+=1 end
			end
		elseif byte==96 then
			kind=4
			--One token owns the complete interpolation, including nested expressions.
			local braces = {0}
			local depth = 1
			ptr+=1
			while ptr<=length and depth>0 do
				local b = string.byte(source,ptr)
				if braces[depth]==0 then
					local p = string.find(source,"[`{\\\r\n]",ptr)
					if not p then ptr=length+1;break end
					b=string.byte(source,p)
					ptr=p+1
					if b==92 then
						if string.sub(source,ptr,ptr+1)=="u{" then ptr+=2
						elseif string.byte(source,ptr)==122 then
							local _,last = string.find(source,"^%s*",ptr+1)
							ptr=(last::number)+1
						elseif string.byte(source,ptr)==13 and string.byte(source,ptr+1)==10 then ptr+=2
						else ptr+=1 end
					elseif b==123 then braces[depth]=1
					elseif b==10 or b==13 then closing=p;finish=p;ptr=p;depth=0
					else
						braces[depth]=nil
						depth-=1
						if depth==0 then closing=p;finish=ptr end
					end
				elseif b==34 or b==39 then
					local pattern = if b==34 then "[\"\\\r\n]" else "['\\\r\n]"
					ptr+=1
					while ptr<=length do
						local p = string.find(source,pattern,ptr)
						if not p then ptr=length+1;break end
						if string.byte(source,p)==b then ptr=p+1;break end
						local nextByte=string.byte(source,p)
						if nextByte==10 or nextByte==13 then ptr=p;break end
						ptr=p+2
						if string.byte(source,p+1)==122 then
							local _,last=string.find(source,"^%s*",ptr)
							ptr=(last::number)+1
						elseif string.byte(source,p+1)==13 and string.byte(source,ptr)==10 then ptr+=1 end
					end
				elseif b==96 then
					depth+=1
					braces[depth]=0
					ptr+=1
				elseif b==123 then braces[depth]+=1;ptr+=1
				elseif b==125 then braces[depth]-=1;ptr+=1
				elseif b==91 or b==45 and string.byte(source,ptr+1)==45 then
					local isComment = b==45
					local _,last,equals = string.find(source,"^%[(=*)%[",ptr+(if isComment then 2 else 0))
					if last then
						local _,closeEnd = string.find(source,"]"..(equals::string).."]",last+1,true)
						ptr=if closeEnd then closeEnd+1 else length+1
					elseif isComment then ptr=string.find(source,"\n",ptr+2,true) or length+1
					else ptr+=1 end
				else ptr+=1 end
			end
		else ptr+=1;continue end

		local contentChar = content-lineStart+1
		local endLine = parse_line
		local endChar = 0
		local closeChar = 0
		local newline = string.find(source,"\n",open,true)
		while newline and newline<ptr do
			parse_line+=1
			lineStart=newline+1
			newline=string.find(source,"\n",lineStart,true)
		end
		if finish>0 then
			endLine=parse_line
			endChar=closing-lineStart+1
			closeChar=finish-lineStart+1
		else endLine=0 end

		if kind==0 then continue end
		local position = 4+count*25
		if position+25>capacity then
			capacity*=2
			local expanded = buffer.create(capacity)
			buffer.copy(expanded,4,ast,4,count*25)
			ast=expanded
		end
		count+=1
		buffer.writeu8(ast,position,kind)
		buffer.writeu32(ast,position+1,openLine)
		buffer.writeu32(ast,position+5,openChar)
		buffer.writeu32(ast,position+9,contentChar)
		buffer.writeu32(ast,position+13,endLine)
		buffer.writeu32(ast,position+17,endChar)
		buffer.writeu32(ast,position+21,closeChar)
		if markerEnd>0 and not isClose and (kind==6 or directive=="func" or kind>=10) then
			local slot=count*16
			scopes[slot+8]=name or ""
			scopes[slot+9]=string.sub(source,open,if parameterStart>0 then parameterStart-1 else content-1)
			if kind==10 or kind==11 then
				scopes[slot]=""
				scopes[slot+1]=content-open
				scopes[slot+5]=1
				if kind==11 then scopes[slot+4]=parameterClosed end
			elseif kind==6 then
				scopes[slot]=if bodyStart>0 then string.sub(source,bodyStart,if bodyEnd>0 then bodyEnd-1 else length) else ""
				scopes[slot+1]=if bodyStart>0 then bodyStart-open else -1
				scopes[slot+5]=if bodyStart>0 then 1 else 0
			else
				scopes[slot]=parameter or ""
				scopes[slot+1]=if parameterStart>0 then parameterStart-open else argumentAnchor-open
				scopes[slot+4]=parameterClosed
				scopes[slot+5]=if parameterStart>0 then 1 else 0
			end
			if completer then scopes[slot+2]=completer;scopes[slot+11]=completionClosed end
			if completionValue~=nil then scopes[slot+10]=completionValue end
			for binding=1,2 do
				local target=if binding==1 then completionNameStart else linterNameStart
				if target==0 then continue end
				local delta,lastBreak=0,open-1
				local bindingBreak=string.find(source,"\n",open,true)
				while bindingBreak and bindingBreak<target do delta+=1;lastBreak=bindingBreak;bindingBreak=string.find(source,"\n",bindingBreak+1,true) end
				scopes[slot+10+binding*2]=delta
				scopes[slot+11+binding*2]=if delta==0 then target-open else target-lastBreak
			end
			if linter then scopes[slot+3]=linter end
			local offset=scopes[slot+1]::number
			if offset>=0 then
				local firstBody=open+offset
				local delta,lastBreak=0,open-1
				local scopeBreak=string.find(source,"\n",open,true)
				while scopeBreak and scopeBreak<firstBody do
					delta+=1;lastBreak=scopeBreak;scopeBreak=string.find(source,"\n",scopeBreak+1,true)
				end
				scopes[slot+6]=delta
				scopes[slot+7]=if delta==0 then offset else firstBody-lastBreak
			end
		end
		if markerEnd>0 and not isClose and (directive=="include" or directive=="func" or directive=="copy" or directive=="live") then
			active=position
			activeBody=content
		elseif kind==6 or directive=="def_func" or kind==8 or kind==9 then
			if bodyEnd>0 then
				local body = string.sub(source,bodyStart,bodyEnd-1)
				if kind==6 then
					local indent = string.match(string.sub(source,open-openChar+1,open-1),"^\t*")::string
					body=string.gsub(body,"\r\n","\n")
					body=string.gsub(body,"\n"..indent.."\t?","\n")
					body=string.gsub(body,"^\n","")
					body=string.gsub(body,"\n[ \t]*$","")
					if headers==EmptyDefinitions then headers={} end
					headers[count*2]=name::string
					headers[count*2+1]=body
				else
					if functions==EmptyDefinitions then functions={} end
					functions[count*2]=name::string
					functions[count*2+1]="return function("..(parameter::string)..")\n"..body.."\nend"
				end
			end
		elseif finish==0 and markerEnd==0 then complete=false end
		if (kind==6 or directive=="def_func" or kind==8 or kind==9) and finish==0 then complete=false end
	end
	buffer.writeu32(ast,0,count)
	return ast,headers,functions,complete and (active==0 or buffer.readu32(ast,active+13)~=0),active>0,scopes
end

--One correction owns the envelope of an event's edits, in old coordinates.
--Prefix/suffix tokens are retained; a newly open lexical region extends to EOF.
--#header<KeepHeaderDefinitions>
--[====[if not next(@current@) then @current@=EmptyDefinitions
else
 local unchanged=true
 for slot,value in @current@ do if @previous@[slot]~=value then unchanged=false;break end end
 if unchanged then for slot in @previous@ do if @current@[slot]==nil then unchanged=false;break end end end
 if unchanged then @current@=@previous@ end
end]====]
local CorrectTokens = function(document:ScriptDocument,changes:DocumentChanged,ast:buffer,headers:Definitions,functions:Definitions,previousScopes:ScopeDefinitions?):(buffer,Definitions,Definitions,ScopeDefinitions)
	local scopes=previousScopes or {}
	if #changes==0 then return ast,headers,functions,scopes end
	local count = buffer.readu32(ast,0)
	--Plain insertions inside literal content cannot change its delimiters.
	--Short strings additionally exclude insertion immediately after a backslash.
	if #changes==1 then
		local change=changes[1]
		local first=change.range.start
		local last=change.range["end"]
		if first.line==last.line and first.character==last.character and #change.text>0 and not string.find(change.text,"[\"'`\\%[%]=\r\n]") then
			for p=4,4+(count-1)*25,25 do
				local line=buffer.readu32(ast,p+1)
				if line>first.line then break end
				local kind=buffer.readu8(ast,p)
				if kind==10 or kind==11 then
					local lastLine=buffer.readu32(ast,p+13)
					if lastLine==0 or lastLine>=first.line then break end
				end
				if kind~=1 and kind~=2 and kind~=3 then continue end
				--A long comment's first line can become an inline directive.
				if kind==1 and line==first.line then continue end
				local endLine=buffer.readu32(ast,p+13)
				if (line<first.line or first.character>=buffer.readu32(ast,p+9)) and (endLine==0 or endLine>first.line or endLine==first.line and first.character<=buffer.readu32(ast,p+17)) then
					if kind~=1 then
						local before=GetText(document,first.line,1,first.line,first.character)
						if string.byte(before,-1)==92 then break end
					end
					local delta=#change.text
					if scopes[0] then scopes[0]=2 end
					for q=4,4+(count-1)*25,25 do
						local start=buffer.readu32(ast,q+1)
						if start>first.line then break end
						if start==first.line and buffer.readu32(ast,q+5)>=first.character then
							buffer.writeu32(ast,q+5,buffer.readu32(ast,q+5)+delta)
							buffer.writeu32(ast,q+9,buffer.readu32(ast,q+9)+delta)
						end
						if buffer.readu32(ast,q+13)==first.line then
							if buffer.readu32(ast,q+17)>=first.character then buffer.writeu32(ast,q+17,buffer.readu32(ast,q+17)+delta) end
							if buffer.readu32(ast,q+21)>=first.character then buffer.writeu32(ast,q+21,buffer.readu32(ast,q+21)+delta) end
						end
					end
					return ast,headers,functions,scopes
				end
			end
		end
	end
	local lineCount=GetLineCount(document)
	--Single-line ordinary code cannot change a flat region's marker boundaries.
	--Token-owned text still takes the literal path above or the bounded rescan.
	if #changes==1 then
		local change=changes[1]
		local first,last=change.range.start,change.range["end"]
		if first.line==last.line and not string.find(change.text,"[-\"'`\\%[%]{}\r\n]") then
			local owned=false
			for p=4,4+(count-1)*25,25 do
				local line=buffer.readu32(ast,p+1)
				if line>first.line then break end
				local ending=buffer.readu32(ast,p+13)
				if ending==0 or ending>=first.line then
					local from=if line==first.line then buffer.readu32(ast,p+5) else 1
					local to=if ending==first.line then buffer.readu32(ast,p+21) else math.huge
					if first.character<=to and last.character>=from then owned=true;break end
				end
			end
			if not owned then
				local line=if first.line<lineCount then GetText(document,first.line,1,first.line+1,1) else GetText(document,first.line,1)
				if not string.find(line,"[-\"'`\\%[%]{}]") then return ast,headers,functions,scopes end
			end
		end
	end
	local startLine = math.huge
	local stopLine = 0
	local lineShift = 0
	for _,change in changes do
		local range = change.range
		startLine=math.min(startLine,range.start.line)
		stopLine=math.max(stopLine,range["end"].line+1)
		local added = 0
		local ptr = 1
		while true do
			local nextLine = string.find(change.text,"\n",ptr,true)
			if not nextLine then break end
			added+=1
			ptr=nextLine+1
		end
		lineShift+=added-(range["end"].line-range.start.line)
	end
	local flatRegion=false
	--A later closer can extend the preceding flat generated region.
	for ordinal=count,1,-1 do
		local p=4+(ordinal-1)*25
		local first=buffer.readu32(ast,p+1)
		if first>=startLine then continue end
		local kind=buffer.readu8(ast,p)
		if kind~=5 and kind~=10 and kind~=11 and (kind~=7 or functions[ordinal*2]~=nil) then continue end
		local last=buffer.readu32(ast,p+13)
		if last~=first or buffer.readu32(ast,p+9)~=buffer.readu32(ast,p+21) then startLine=first;flatRegion=true;break end
	end
	local prefix = 0
	local suffix = count
	local toEOF = false
	for i=1,count do
		local p = 4+(i-1)*25
		local first = buffer.readu32(ast,p+1)
		local last = buffer.readu32(ast,p+13)
		if first<startLine then
			if last==0 or last>=startLine then startLine=first else prefix=i end
		end
		if first<stopLine then
			local kind=buffer.readu8(ast,p)
			if (kind==5 or kind==10 or kind==11 or kind==7 and functions[i*2]==nil) and (last~=first or buffer.readu32(ast,p+9)~=buffer.readu32(ast,p+21)) then flatRegion=true end
			suffix=i
			if last==0 then toEOF=true
			elseif last>=stopLine then stopLine=last+1 end
		else suffix=i-1;break end
	end
	--A token ending on the restart line still supplies that line's lexical state.
	for ordinal=prefix,1,-1 do
		local p=4+(ordinal-1)*25
		local first=buffer.readu32(ast,p+1)
		local last=buffer.readu32(ast,p+13)
		if first>=startLine or last==0 or last>=startLine then
			startLine=math.min(startLine,first)
			prefix=ordinal-1
		end
	end
	local newStop = stopLine+lineShift
	local text:string
	--GetText cannot address a fictitious line after EOF.
	if toEOF or newStop>lineCount then text=GetText(document,startLine,1);toEOF=true
	else text=GetText(document,startLine,1,newStop,1) end
	local changed,newHeaders,newFunctions,complete,pending,newScopes = ScanAST(text,startLine,1)
	if (flatRegion or pending) and not toEOF then
		local boundary=0
		for ordinal=suffix+1,count do
			local p=4+(ordinal-1)*25
			local first=buffer.readu32(ast,p+1)
			if buffer.readu8(ast,p)>=5 and (buffer.readu32(ast,p+13)~=first or buffer.readu32(ast,p+9)~=buffer.readu32(ast,p+21)) then boundary=ordinal;break end
		end
		if boundary==0 then
			text=GetText(document,startLine,1)
			toEOF=true
		else
			stopLine=buffer.readu32(ast,4+(boundary-1)*25+1)
			newStop=stopLine+lineShift
			text=GetText(document,startLine,1,newStop,buffer.readu32(ast,4+(boundary-1)*25+5))
			suffix=boundary-1
		end
		changed,newHeaders,newFunctions,complete,pending,newScopes=ScanAST(text,startLine,1)
	end
	if not complete and not toEOF then
		text=GetText(document,startLine,1)
		changed,newHeaders,newFunctions,complete,pending,newScopes=ScanAST(text,startLine,1)
		toEOF=true
	end
	if toEOF then suffix=count end
	local inserted = buffer.readu32(changed,0)
	local removed = suffix-prefix
	local newCount = count-removed+inserted
	local retained = (count-suffix)*25
	--Compare only rescanned bytes before the in-place splice. No AST snapshot.
	if scopes[0]==1 then
		if inserted~=removed or retained>0 and lineShift~=0 then scopes[0]=2
		else
			local offset=prefix*25
			local stop=4+inserted*25
			local at=4
			while at+4<=stop do
				if buffer.readu32(ast,offset+at)~=buffer.readu32(changed,at) then scopes[0]=2;break end
				at+=4
			end
			while at<stop and scopes[0]==1 do
				if buffer.readu8(ast,offset+at)~=buffer.readu8(changed,at) then scopes[0]=2;break end
				at+=1
			end
		end
	end
	local destination = 4+(prefix+inserted)*25
	local source = 4+suffix*25
	local needed = 4+newCount*25
	if needed>buffer.len(ast) then
		local expanded = buffer.create(math.max(needed,buffer.len(ast)*2))
		buffer.copy(expanded,4,ast,4,prefix*25)
		if retained>0 then buffer.copy(expanded,destination,ast,source,retained) end
		ast=expanded
	elseif retained>0 and destination~=source then buffer.copy(ast,destination,ast,source,retained) end
	buffer.copy(ast,4+prefix*25,changed,4,inserted*25)
	if lineShift~=0 then
		for p=destination,needed-25,25 do
			buffer.writeu32(ast,p+1,buffer.readu32(ast,p+1)+lineShift)
			local last = buffer.readu32(ast,p+13)
			if last~=0 then buffer.writeu32(ast,p+13,last+lineShift) end
		end
	end
	--Ordinals preserve duplicate definitions and naturally restore a shadowed one
	--when its later definition is removed. Unchanged body strings stay shared.
	local resultHeaders:Definitions = EmptyDefinitions
	local resultFunctions:Definitions = EmptyDefinitions
	if next(headers) or next(newHeaders) then
		resultHeaders={}
		for slot,value in headers do
			local ordinal=slot//2
			if ordinal<=prefix then resultHeaders[slot]=value
			elseif ordinal>suffix then resultHeaders[slot+(inserted-removed)*2]=value end
		end
		for slot,value in newHeaders do resultHeaders[slot+prefix*2]=value end
	end
	if next(functions) or next(newFunctions) then
		resultFunctions={}
		for slot,value in functions do
			local ordinal=slot//2
			if ordinal<=prefix then resultFunctions[slot]=value
			elseif ordinal>suffix then resultFunctions[slot+(inserted-removed)*2]=value end
		end
		for slot,value in newFunctions do resultFunctions[slot+prefix*2]=value end
	end
	buffer.writeu32(ast,0,newCount)
	local resultScopes:ScopeDefinitions={}
	for slot,value in scopes do
		local ordinal=slot//16
		if ordinal<=prefix then resultScopes[slot]=value
		elseif ordinal>suffix then resultScopes[slot+(inserted-removed)*16]=value end
	end
	for slot,value in newScopes do resultScopes[slot+prefix*16]=value end
	--#func<Inline>(KeepHeaderDefinitions;current=resultHeaders;previous=headers)
	if not next(resultHeaders) then resultHeaders=EmptyDefinitions
	else
	 local unchanged=true
	 for slot,value in resultHeaders do if headers[slot]~=value then unchanged=false;break end end
	 if unchanged then for slot in headers do if resultHeaders[slot]==nil then unchanged=false;break end end end
	 if unchanged then resultHeaders=headers end
	end
	--\func
	--#func<Inline>(KeepHeaderDefinitions;current=resultFunctions;previous=functions)
	if not next(resultFunctions) then resultFunctions=EmptyDefinitions
	else
	 local unchanged=true
	 for slot,value in resultFunctions do if functions[slot]~=value then unchanged=false;break end end
	 if unchanged then for slot in functions do if resultFunctions[slot]==nil then unchanged=false;break end end end
	 if unchanged then resultFunctions=functions end
	end
	--\func
	return ast,resultHeaders,resultFunctions,resultScopes
end
--INCLUDE TOKEN CORE END
--INCLUDE EXPANSION BEGIN
local ResolveDefinitions = function(definitions:Definitions,ast:buffer?,kind:number?):{[string]:string}
	local values={}::{[string]:string}
	local latest={}::{[string]:number}
	for slot,name in definitions do
		if slot%2~=0 or ast and kind and buffer.readu8(ast,4+(slot//2-1)*25)~=kind and not (kind==6 and buffer.readu8(ast,4+(slot//2-1)*25)==10) then continue end
		local previous=latest[name]
		if not previous or slot>previous then latest[name]=slot;values[name]=definitions[slot+1] end
	end
	return values
end
type Request_Analysis = {
	["script"]: LuaSourceContainer,
}

type Response_Analysis = {
	diagnostics:Diagnostics_Analysis_List
}
type Diagnostics_Analysis_List = {
	[number]:Diagnostics_Analysis
};
type Diagnostics_Analysis = {
	range: {
		start: {
			line: number,
			character: number,
		},
		["end"]: {
			line: number,
			character: number,
		},
	},
	code: string?,
	message: string,
	severity: Enum.Severity?,
	codeDescription: { href: string }?,
}




local AnalysisResponses={}::{[ScriptDocument]:Response_Analysis}
local AnalysisWorkers={}::{[ScriptDocument]:thread}
local AnalysisDirty={}::{[ScriptDocument]:boolean}
local AST_ = {}::{[ScriptDocument]:buffer}
local DocumentScopes = {}::{[ScriptDocument]:ScopeDefinitions}
local SyncedMacroScopes = {}::{[ScriptDocument]:string|ScopeDefinitions}
local PendingSelection={}::{[ScriptDocument]:{number}}
local ResolvedHeaders = {}::{[ScriptDocument]:{[string]:string}}
local ResolvedFunctions = {}::{[ScriptDocument]:{[string]:string}}
local Local_Headers = {}::{[ScriptDocument]:Definitions}
local Local_Functions = {}::{[ScriptDocument]:Definitions}
local IsCommandBar:index<ScriptDocument,"IsCommandBar">
IsCommandBar = function(document:ScriptDocument):boolean
	local method=document.IsCommandBar
	IsCommandBar=method
	return method(document)
end::typeof(IsCommandBar)

local TokenChangeConnection = Connect(ScriptEditorService.TextDocumentDidChange,function(document:ScriptDocument,changes:DocumentChanged):()
	local ast=AST_[document]
	if not ast then return end
	AnalysisResponses[document]=nil
	if AnalysisWorkers[document] then AnalysisDirty[document]=true end
	local oldHeaders,oldFunctions=Local_Headers[document],Local_Functions[document]
	local corrected,headers,functions,scopes=CorrectTokens(document,changes,ast,oldHeaders,oldFunctions,DocumentScopes[document])
	DocumentScopes[document]=scopes
	local synced=SyncedMacroScopes[document]
	if synced then
		local matching=type(synced)=="string" and GetText(document)==synced
		SyncedMacroScopes[document]=if matching then scopes else nil
		local selection=PendingSelection[document]
		if selection then
			PendingSelection[document]=nil
			if matching then
				task.defer(function():()
					if SyncedMacroScopes[document]~=scopes or StudioService.ActiveScript~=document:GetScript() then return end
					local ok,restored,issue=pcall(document.ForceSetSelectionAsync,document,selection[3],selection[4],selection[5],selection[6])
					if not ok or restored==false then warn("[Include] Could not restore selection: "..tostring(if ok then issue else restored),document) end
				end)
			end
		end
	end
	AST_[document],Local_Headers[document],Local_Functions[document]=corrected,headers,functions
	if headers~=oldHeaders then
		local previous=ResolvedHeaders[document]
		if previous then
			local current=ResolveDefinitions(headers)
			local changed=false
			for name,value in current do if previous[name]~=value then changed=true;break end end
			if not changed then for name in previous do if current[name]==nil then changed=true;break end end end
			if changed then ResolvedHeaders[document]=current end
		end
	end
	if functions~=oldFunctions then
		local previous=ResolvedFunctions[document]
		if previous then
			local current=ResolveDefinitions(functions,corrected,7)
			local changed=false
			for name,value in current do if previous[name]~=value then changed=true;break end end
			if not changed then for name in previous do if current[name]==nil then changed=true;break end end end
			if changed then ResolvedFunctions[document]=current end
		end
	end
end)
local TokenOpenConnection = Connect(ScriptEditorService.TextDocumentDidOpen,function(document:ScriptDocument):()
	if IsCommandBar(document) then return end
	local bindImport=ImportEditors[document:GetScript()]
	if bindImport then bindImport(document);return end
	local ast,headers,functions,_,_,scopes=ScanAST(GetText(document),1,1)
	AST_[document],Local_Headers[document],Local_Functions[document],DocumentScopes[document]=ast,headers,functions,scopes
end)
local TokenCloseConnection = Connect(ScriptEditorService.TextDocumentDidClose,function(document:ScriptDocument):()
	AnalysisResponses[document]=nil
	AnalysisWorkers[document]=nil
	AnalysisDirty[document]=nil
	DocumentMacros[document]=nil
	DocumentScopes[document]=nil
	SyncedMacroScopes[document]=nil
	PendingSelection[document]=nil
	ResolvedHeaders[document]=nil
	ResolvedFunctions[document]=nil
	AST_[document]=nil
	Local_Headers[document]=nil
	Local_Functions[document]=nil
end)
for _,value in GetScriptDocuments(ScriptEditorService) do
	local document=value::ScriptDocument
	if IsCommandBar(document) then continue end
	local ast,headers,functions,_,_,scopes=ScanAST(GetText(document),1,1)
	AST_[document],Local_Headers[document],Local_Functions[document],DocumentScopes[document]=ast,headers,functions,scopes
end

local MacroReport:((ScriptDocument,number,number,string,string,string,{[string]:string},LintRows?)->())?=nil
local GetMacro=function(key:string,localSource:string?,document:ScriptDocument?):MacroRun
	local moduleSource=localSource or Function_List_Code[key]
	if not moduleSource then error("[Include] Function <"..key.."> not found",0) end
	local cache:CompiledMap?=MacroCache
	if localSource then
		cache=nil
		if document and AST_[document] then
			cache=DocumentMacros[document]
			if not cache then cache={};DocumentMacros[document]=cache end
		end
	end
	--#live<struct>&<struct>
	local cached--[[Compiled]]=if cache then cache[key] else nil
	local run:MacroRun
	if cached and cached--[[Source]][1]::string==moduleSource then
		run=cached--[[Run]][2]::MacroRun
		if localSource then return run end
	else
		local module=Instance.new("ModuleScript")
		module.Name="Include macro: "..key
		module.Archivable=false
		module.Parent=script
		local success,result=pcall(UpdateSourceAsync,ScriptEditorService,module,function():string
			return if localSource then "--!optimize 2\n"..moduleSource else moduleSource
		end)
		if success then success,result=pcall(require,module) end
		Destroy(module)
		if not success then error("[Include] Function <"..key..">: "..(if type(result)=="string" then result::string elseif type(result)=="number" or type(result)=="boolean" or type(result)=="nil" then tostring(result) else "Non-string error ("..type(result)..")"),0) end
		if type(result)~="function" then error("[Include] Function <"..key.."> must return a function",0) end
		run=result::MacroRun
		if cache and (not localSource or document and AST_[document]) then
			local compiled--[[Compiled]]:CompiledEntry={--[[Source]][1]=moduleSource,--[[Run]][2]=run}
			cache[key]=compiled
		end
	end
	--\live
	--Slot zero tracks token dependencies across calls in the same env pass.
	local scopes=if document then DocumentScopes[document] else nil
	if scopes and not scopes[0] then
		local arity,variadic=debug.info(run,"a")
		if arity>=8 or variadic then scopes[0]=1 end
	end
	return run
end
local MacroNamespace=function(sources:{[string]:string},localScope:boolean,document:ScriptDocument?,returns:boolean,target:LuaSourceContainer?):MacroFunctions
	local namespace:MacroFunctions={}
	for name,source in sources do
		namespace[name]=function(value,headers,local_headers,global_functions,local_functions,env,apply,ast,index,sourceScript:LuaSourceContainer?,...)
			local run=GetMacro(name,if localScope then source else nil,document)
			local success,result,lint=pcall(run,value,headers,local_headers,global_functions,local_functions,env,if apply==nil then returns else apply,ast,index,sourceScript or target,...)
			if not success then error("[Include] Function <"..name..">: "..(if type(result)=="string" then result::string elseif type(result)=="number" or type(result)=="boolean" or type(result)=="nil" then tostring(result) else "Non-string error ("..type(result)..")"),0) end
			return result,lint
		end
	end
	return namespace
end
local RunMacro = function(key:string,argument:string?,headers:{[string]:string},functions:{[string]:string},document:ScriptDocument?,line:number,ast:buffer,index:number,ordinal:number,macroIndex:number,returns:boolean,target:LuaSourceContainer?,environment:MacroEnvironment?,globalCalls:MacroFunctions?,localCalls:MacroFunctions?):(string?,LintRows?)
	local localSource=functions[key]
	local moduleSource=localSource or Function_List_Code[key]
	if not moduleSource then error("[Include] Function <"..key.."> not found at line "..line,0) end
	local run=GetMacro(key,localSource,document)
	local success,result,lint=pcall(run,argument,Header_List_Code,headers,globalCalls or MacroNamespace(Function_List_Code,false,document,returns,target),localCalls or MacroNamespace(functions,true,document,returns,target),environment or {},returns,ast,index,target)
	local failure:string?=nil
	if not success then failure="[Include] Function <"..key.."> at line "..line..": "..(if type(result)=="string" then result::string elseif type(result)=="number" or type(result)=="boolean" or type(result)=="nil" then tostring(result) else "Non-string error ("..type(result)..")")
	elseif result~=nil and type(result)~="string" and buffer.readu8(ast,index)~=12 then failure="[Include] Function <"..key.."> must return a string or nil" end
	local report=MacroReport
	if returns and ScriptAnalisis_bool and document and report then report(document,ordinal,macroIndex,key,argument or "",moduleSource,headers,if failure then {{1,#(argument or ""),Enum.Severity.Error,failure}} else lint) end
	if failure then error(failure,0) end
	return result,lint
end

local UpdateInclude = function(source:string,ast:buffer,headerDefinitions:Definitions,functionDefinitions:Definitions,document:ScriptDocument?,scopes:ScopeDefinitions?,target:LuaSourceContainer?,selection:{number}?):string
	local firstDirective=0
	for p=4,4+(buffer.readu32(ast,0)-1)*25,25 do
		if buffer.readu8(ast,p)>=5 then firstDirective=p;break end
	end
	if firstDirective==0 then return source end
	local headers=(if document then ResolvedHeaders[document] else nil) or ResolveDefinitions(headerDefinitions)
	local functions=(if document then ResolvedFunctions[document] else nil) or ResolveDefinitions(functionDefinitions,ast,7)
	if document and AST_[document] then
		ResolvedHeaders[document],ResolvedFunctions[document]=headers,functions
	end
	local lines={1}
	local nextLine=string.find(source,"\n",1,true)
	while nextLine do
		table.insert(lines,nextLine+1)
		nextLine=string.find(source,"\n",nextLine+1,true)
	end
	local output={}
	local shift=0
	if selection then
		selection[1]=lines[selection[1]]+selection[2]-1
		selection[2]=lines[selection[3]]+selection[4]-1
	end
	local environment:MacroEnvironment={}
	local globalCalls=MacroNamespace(Function_List_Code,false,document,true,target)
	local localCalls=MacroNamespace(functions,true,document,true,target)
	local cursor=1
	local macroIndex=0
	for p=firstDirective,4+(buffer.readu32(ast,0)-1)*25,25 do
		local kind=buffer.readu8(ast,p)
		if kind<5 then continue end
		local line=buffer.readu32(ast,p+1)
		local open=lines[line]+buffer.readu32(ast,p+5)-1
		if open<cursor then continue end
		local content=lines[line]+buffer.readu32(ast,p+9)-1
		local marker=string.sub(source,open,content-1)
		local last=buffer.readu32(ast,p+13)
		if last==0 then error("[Include] Unterminated directive at line "..line,0) end
		local ordinal=(p-4)//25+1
		local slot=ordinal*16
		if kind==6 or (kind==10 and scopes and scopes[slot+8]~=nil) or functionDefinitions[ordinal*2] then continue end
		local _,wordEnd=string.find(marker,"#[%a_]+")
		--#func<Inline>(ReadName;source=marker;offset=(wordEnd or 0)+1;first=nameFirst;last=nameEnd)
		local _,nameFirst=string.find(marker,"^[ \t]*<",(wordEnd or 0)+1)
		local nameEnd:number?=nil
		if nameFirst then
		 local nameFirstDepth=1
		 local nameFirstCursor=nameFirst+1
		 while true do
		  local nameFirstMark=string.find(marker,"[<>\r\n]",nameFirstCursor)
		  if not nameFirstMark then break end
		  local nameFirstByte=string.byte(marker,nameFirstMark)
		  if nameFirstByte==60 then nameFirstDepth+=1
		  elseif nameFirstByte==62 then
		   nameFirstDepth-=1
		   if nameFirstDepth==0 then nameEnd=nameFirstMark;break end
		  else break end
		  nameFirstCursor=nameFirstMark+1
		 end
		end
		--\func
		local key=if nameFirst and nameEnd then string.sub(marker,nameFirst+1,nameEnd-1) else nil
		local macro=kind==7 or kind==11 or kind==12
		local argument:string?=nil
		if macro then
			argument=if scopes then scopes[slot]::string elseif kind==11 then string.sub(source,content,lines[last]+buffer.readu32(ast,p+17)-2) elseif nameEnd then string.match(marker,"^[ \t]*%((.*)%)",nameEnd+1) or "" else nil
			if scopes and scopes[slot+4]~=1 then error("[Include] Invalid macro argument or linter binding at line "..line,0) end
		end
		if not key then error("[Include] Unmatched closing directive at line "..line,0) end
		if key=="" then continue end --Explicit Empty (none) blocks retain their contents.
		local expanded:string
		if macro then
			macroIndex+=1
			local result=RunMacro(key,if scopes and scopes[slot+5]==0 then nil else argument,headers,functions,document,line,ast,p,ordinal,macroIndex,true,target,environment,globalCalls,localCalls)
			if kind==12 then continue end
			expanded=result or ""
		else
			expanded=headers[key] or Header_List_Code[key]
			if not expanded then error("[Include] Header <"..key.."> not found at line "..line,0) end
		end
		local endContent=lines[last]+buffer.readu32(ast,p+17)-1
		local close=lines[last]+buffer.readu32(ast,p+21)-1
		table.insert(output,string.sub(source,cursor,content-1))
		local bodyIndex=#output+1
		if string.sub(marker,1,4)=="--[[" or string.find(marker,"^%-%-%[=+%[") then
			table.insert(output,expanded)
		elseif kind==11 then
			if string.byte(expanded,1)~=10 and string.byte(expanded,1)~=13 then table.insert(output,"\n") end
			table.insert(output,expanded)
			if #expanded>0 and not string.find(expanded,"\n[ \t]*$") then table.insert(output,"\n"..(string.match(string.sub(source,lines[last],endContent-1),"^[ \t]*") or "")) end
		else
			local indent=string.match(string.sub(source,lines[line],open-1),"^[ \t]*")::string
			if expanded=="" then table.insert(output,"\n"..indent)
			else
				local first=string.byte(expanded,1)
				if first~=10 and first~=13 then table.insert(output,"\n"..indent) end
				table.insert(output,(string.gsub(expanded,"\n","\n"..indent)))
				if string.byte(expanded,-1)~=10 then table.insert(output,"\n"..indent) end
			end
		end
		if selection then
			local size=0
			for i=bodyIndex,#output do size+=#output[i] end
			local delta=size-(endContent-content)
			if delta~=0 then
				for i=1,2 do
					local offset=selection[i]-shift
					if offset>=endContent then selection[i]+=delta
					elseif offset>content then selection[i]=shift+content+math.min(offset-content,size) end
				end
				shift+=delta
			end
		end
		table.insert(output,string.sub(source,endContent,close-1))
		cursor=close
	end
	table.insert(output,string.sub(source,cursor))
	local report=MacroReport
	if ScriptAnalisis_bool and document and report then report(document,0,macroIndex,"","","",headers,nil) end
	local expanded=table.concat(output)
	if selection and expanded~=source then
		local line,start=1,1
		local first=if selection[1]<=selection[2] then 1 else 2
		for i=first,3-first,3-2*first do
			local offset=math.min(selection[i],#expanded+1)
			if offset<=#expanded then offset=utf8.offset(expanded,0,offset)::number end
			while true do
				local newline=string.find(expanded,"\n",start,true)
				if not newline or newline>=offset then break end
				start=newline+1;line+=1
			end
			selection[i*2+1]=line;selection[i*2+2]=offset-start+1
		end
	end
	return expanded
end

local UpdateAsyncCode = function(doc:ScriptDocument?,target:LuaSourceContainer):boolean
	local source:string
	local ast,headers,functions
	local scopes:ScopeDefinitions?=nil
	if doc and AST_[doc] then
		source=GetText(doc)
		ast,headers,functions=AST_[doc],Local_Headers[doc],Local_Functions[doc]
		scopes=DocumentScopes[doc]
	else
		source=GetEditorSource(ScriptEditorService,target)
		local _,_
		ast,headers,functions,_,_,scopes=ScanAST(source,1,1)
	end
	if doc and AST_[doc] then
		SyncedMacroScopes[doc]=source
		AnalysisResponses[doc]=nil
		if AnalysisWorkers[doc] then AnalysisDirty[doc]=true end
	end
	local selection=if doc and StudioService.ActiveScript==target then {doc:GetSelection()}::{number} else nil
	local success,expanded=pcall(UpdateInclude,source,ast,headers,functions,doc,scopes,target,selection)
	if doc then
		AnalysisResponses[doc]=nil
		if AnalysisWorkers[doc] then AnalysisDirty[doc]=true end
	end
	if not success then
		if doc then SyncedMacroScopes[doc]=nil end
		warn(expanded,target);return false
	end
	if expanded==source then
		if doc and SyncedMacroScopes[doc]==source then SyncedMacroScopes[doc]=scopes end
		return true
	end
	local applied=false
	local saved,reason=pcall(UpdateSourceAsync,ScriptEditorService,target,function(current:string):string?
		if current~=source then applied=false;return nil end
		applied=true
		if doc and AST_[doc] then SyncedMacroScopes[doc]=expanded;PendingSelection[doc]=selection end
		return expanded
	end)
	if not saved then
		if doc then SyncedMacroScopes[doc]=nil;PendingSelection[doc]=nil end
		warn("[Include] "..tostring(reason),target);return false
	end
	if not applied then
		if doc then SyncedMacroScopes[doc]=nil;PendingSelection[doc]=nil end
		warn("[Include] Source changed during expansion. Sync again",target);return false
	end
	return true
end

local FuncSyncScriptHeaders = function():(number,number)
	local seen={}::{[Instance]:boolean}
	local updated=0
	local failed=0
	for _,parent in Path_Parsed do
		local targets=GetDescendants(parent)
		if IsA(parent,"LuaSourceContainer") then table.insert(targets,parent) end
		for _,target in targets do
			if seen[target] or not IsA(target,"LuaSourceContainer") then continue end
			seen[target]=true
			--Skip plugin-owned scripts and temporary library editors.
			if target==script or IsDescendantOf(target,script) then continue end
			if LibraryViews[target::LuaSourceContainer] or ImportEditors[target::LuaSourceContainer] or target==ExportScript then continue end
			local doc=FindScriptDocument(ScriptEditorService,target::LuaSourceContainer)
			if UpdateAsyncCode(doc,target::LuaSourceContainer) then updated+=1 else failed+=1 end
		end
	end
	warn("[Include] Sync complete: "..updated.." scripts processed; "..failed.." failed")
	return updated,failed
end

Connect(SyncCodeButton.MouseButton1Click,function():() FuncSyncScriptHeaders() end)
Connect(Action_SyncHeaders.Triggered,function():() FuncSyncScriptHeaders() end)
Connect(Action_SyncCurrent.Triggered,function():()
	local active=StudioService.ActiveScript
	if not active or not IsA(active,"LuaSourceContainer") then return end
	local target=active::LuaSourceContainer
	local doc=FindScriptDocument(ScriptEditorService,target)
	if not doc or IsCommandBar(doc) or target==script or IsDescendantOf(target,script) or ImportEditors[target] or LibraryViews[target] or target==ExportScript then return end
	UpdateAsyncCode(doc,target)
end)
Connect(Action_UpdateHeader.Triggered,function():()
	local active=StudioService.ActiveScript
	local key=SelectedHeader_string
	if not active or not key then warn("[Include] Select a library entry and code first");return end
	local doc=FindScriptDocument(ScriptEditorService,active::LuaSourceContainer)
	if doc then
		LibrarySources[LibraryMode+1][key]=GetSelectedText(doc)
		local notify=LibraryChanged;if notify then notify() end
	end
end)
--INCLUDE EXPANSION END

Connect(path.Focused,function():()
	path.TextColor3=BrightText
end)
Connect(path.FocusLost,function():()
	local text = path.Text
	Path_String=text
	local try = pcall(ParsePath_func,text)
	IsValidPath = try
	if not try then
		path.TextColor3=Color3_Red
		Path_Parsed = def_tab
		return
	end
end)

local ProviderComplete:((Request,Response,buffer,ScriptDocument,string,string)->boolean)?=nil
AutoCompletionCallback = function(request:Request,response:Response):Response
	local doc=request.textDocument.document
	if not doc and request.textDocument.script then doc=FindScriptDocument(ScriptEditorService,request.textDocument.script) end
	if not doc then return response end
	local ast=AST_[doc]
	if not ast then
		if IsCommandBar(doc) then return response end
		local headers,functions,_,_,scopes
		ast,headers,functions,_,_,scopes=ScanAST(GetText(doc),1,1)
		Local_Headers[doc],Local_Functions[doc],DocumentScopes[doc]=headers,functions,scopes
		AST_[doc]=ast
	end
	local lineNumber=request.position.line
	local character=request.position.character
	local line=GetLine(doc,lineNumber)
	local before=string.sub(line,1,character-1)
	local providerComplete=ProviderComplete
	if providerComplete and providerComplete(request,response,ast,doc,before,line) then return response end
	local comment=0
	local search=1
	while true do
		local found=string.find(before,"--",search,true)
		if not found then break end
		comment=found
		search=found+2
	end
	local segment=if comment>0 then string.sub(before,comment) else before
	local _,opening=string.find(segment,"^%-%-%[=*%[#")
	local inline=opening~=nil
	local word:string?
	local tail:string?
	if inline then word,tail=string.match(string.sub(segment,(opening::number)+1),"^([%a_]*)(.*)$")
	else word,tail=string.match(segment,"^%-%-#([%a_]*)(.*)$") end
	if not word then
		if not string.find(before,"^[ \t]*%-?%-?#?[%a_]*$") then return response end
		word=string.match(before,"([%a_]*)$") or ""
		comment=(string.find(before,"[^ \t]") or character)
		tail=""
	end
	local keyword=word::string
	local suffix=tail::string
	if string.find("include",keyword,1,true)~=1 and string.find("header",keyword,1,true)~=1 and string.find("def_func",keyword,1,true)~=1 and string.find("def_autocomplete",keyword,1,true)~=1 and string.find("def_linter",keyword,1,true)~=1 and string.find("func",keyword,1,true)~=1 and string.find("copy",keyword,1,true)~=1 and string.find("live",keyword,1,true)~=1 and string.find("call",keyword,1,true)~=1 then return response end
	for p=4,4+(buffer.readu32(ast,0)-1)*25,25 do
		local first=buffer.readu32(ast,p+1)
		if first>lineNumber then break end
		local last=buffer.readu32(ast,p+13)
		local open=buffer.readu32(ast,p+5)
		if (first<lineNumber or open<character) and (last==0 or last>lineNumber or last==lineNumber and buffer.readu32(ast,p+21)>character) then
			local kind=buffer.readu8(ast,p)
			if kind<=4 then
				if not (kind==1 and first==lineNumber and open==comment and inline) then return response end
			elseif kind>=5 and (first<lineNumber or character>buffer.readu32(ast,p+9) and (last==0 or last>lineNumber or character<=buffer.readu32(ast,p+17))) then return response end
		end
	end
	--Earlier ordinary comments on this line own the remainder of the line.
	local scan=1
	while scan<comment do
		local found=string.find(before,"--",scan,true)
		if not found or found>=comment then break end
		local protectedEnd=0
		for p=4,4+(buffer.readu32(ast,0)-1)*25,25 do
			local first=buffer.readu32(ast,p+1)
			if first>lineNumber then break end
			if buffer.readu8(ast,p)>4 then continue end
			local last=buffer.readu32(ast,p+13)
			local open=if first==lineNumber then buffer.readu32(ast,p+5) else 1
			local close=if last==lineNumber then buffer.readu32(ast,p+21) else character
			if (last==0 or last>=lineNumber) and open<=found and found<close then protectedEnd=close;break end
		end
		if protectedEnd>0 then scan=protectedEnd
		else
			local _,commentOpening,equals=string.find(before,"^%-%-%[(=*)%[",found)
			if not commentOpening then return response end
			local _,closing=string.find(before,"]"..(equals::string).."]",commentOpening+1,true)
			if not closing then return response end
			scan=closing+1
		end
	end
	local indent=string.match(line,"^[ \t]*")::string
	local prefix=if inline then "--[[#" else "--#"
	--#func<Inline>(ReadName;source=suffix;offset=1;first=nameFirst;last=nameEnd)
	local _,nameFirst=string.find(suffix,"^[ \t]*<",1)
	local nameEnd:number?=nil
	if nameFirst then
	 local nameFirstDepth=1
	 local nameFirstCursor=nameFirst+1
	 while true do
	  local nameFirstMark=string.find(suffix,"[<>\r\n]",nameFirstCursor)
	  if not nameFirstMark then break end
	  local nameFirstByte=string.byte(suffix,nameFirstMark)
	  if nameFirstByte==60 then nameFirstDepth+=1
	  elseif nameFirstByte==62 then
	   nameFirstDepth-=1
	   if nameFirstDepth==0 then nameEnd=nameFirstMark;break end
	  else break end
	  nameFirstCursor=nameFirstMark+1
	 end
	end
	--\func
	local hasName=nameFirst~=nil and nameEnd==nil or not nameFirst and string.find(suffix,"^[ \t]+[^<>]*$")~=nil
	if (keyword=="include" or keyword=="func" or keyword=="call" or keyword=="live") and hasName then
		local range={start={line=lineNumber,character=comment+#prefix+#keyword},["end"]={line=lineNumber,character=character}}
		local macro=keyword=="func" or keyword=="call" or keyword=="live"
		local resolved=if macro then ResolvedFunctions else ResolvedHeaders
		local names=resolved[doc]
		if not names then
			names=ResolveDefinitions(if macro then Local_Functions[doc] else Local_Headers[doc],ast,if macro then 7 else 6)
			resolved[doc]=names
		end
		local globalEntries=if macro then Function_List_Code else Header_List_Code
		for scope=1,2 do
			local entries=if scope==1 then names else globalEntries
			local origin=if scope==1 then "(local)" else "(global)"
			for name,code in entries do
				if scope==2 and names[name]~=nil then continue end
				local text=" <"..name..">"
				if keyword=="func" or keyword=="call" then text..="(argument)" end
				local body=if macro then "" else code
				if keyword=="call" then
					if inline then text..="]]" end
				elseif inline then text..="]]"..body.."--[[\\"..keyword.."]]"
				else text..="\n"..indent..(if body=="" or indent=="" then body else (string.gsub(body,"\n","\n"..indent))).."\n"..indent.."--\\"..keyword end
				table.insert(response.items,{label="<"..name..">",kind=Enum.CompletionItemKind.Value,tags={Enum.CompletionItemTag.TypeCorrect},preselect=true,detail=if macro then "Function" else "Header",documentation={value=origin.." "..name..(if macro then " function" else " file")},codeSample=code,textEdit={insert=range,replace=range,newText=text}})
			end
		end
		if keyword=="call" then return response end
		local empty=" <>"..(if keyword=="func" then "()" else "")
		if inline then empty..="]]--[[\\"..keyword.."]]"
		else empty..="\n"..indent.."\n"..indent.."--\\"..keyword end
		table.insert(response.items,{label="Empty (none)",kind=Enum.CompletionItemKind.Value,detail="Unbound block; Sync preserves its contents",textEdit={insert=range,replace=range,newText=empty}})
		return response
	end
	if suffix~="" and not ((keyword=="header" or keyword=="copy" or (keyword=="def_func" or keyword=="def") or keyword=="def_autocomplete" or keyword=="def_linter") and hasName) then return response end
	local typed=if hasName then string.match(suffix,"^[ \t]*<[ \t]*(.*)$") or string.match(suffix,"^[ \t]+([^<>]*)$") else nil
	local range={start={line=lineNumber,character=comment},["end"]={line=lineNumber,character=character}}
	local keywordLength=#keyword
	local name=if typed and typed~="" then typed else "Name"
	if string.sub("include",1,keywordLength)==keyword then
		local text=prefix.."include "
		table.insert(response.items,{label="include",kind=Enum.CompletionItemKind.Keyword,preselect=true,detail="Include Keyword",documentation={value="Sync up code field"},codeSample="--#include <MyHeader>\n\tlocal function MyPrint(val:string):()\n\t\tprint(val)\n\tend\n\t--\\include",textEdit={insert=range,replace=range,newText=text}})
	end
	if string.sub("copy",1,keywordLength)==keyword then
		local text=prefix.."copy <"..name..">"..(if inline then "]]--[[\\copy]]" else "\n"..indent.."\n"..indent.."--\\copy")
		table.insert(response.items,{label="copy",kind=Enum.CompletionItemKind.Keyword,preselect=true,detail="Copy Keyword",documentation={value="Register executable code as a local header"},codeSample=if inline then "--[[#copy <SharedConstants>]]local MAX_PLAYERS=16--[[\\copy]]" else "--#copy <SharedConstants>\n\tlocal MAX_PLAYERS=16\n\t--\\copy",textEdit={insert=range,replace=range,newText=text}})
	end
	if string.sub("live",1,keywordLength)==keyword then
		local text=prefix.."live "
		table.insert(response.items,{label="live",kind=Enum.CompletionItemKind.Keyword,preselect=true,detail="Live Keyword",documentation={value="Pass executable code to a macro function on Sync"},codeSample=if inline then "--[[#live <Optimize>]]local SIZE=2 * 8--[[\\live]]" else "--#live <Optimize>\n\tlocal SIZE=2 * 8\n\t--\\live",textEdit={insert=range,replace=range,newText=text}})
	end
	if not inline and string.sub("header",1,keywordLength)==keyword then
		local text=prefix.."header ".."<"..name..">\n"..indent.."--[[\n"..indent.."\n"..indent.."]]"
		table.insert(response.items,{label="header",kind=Enum.CompletionItemKind.Keyword,preselect=true,detail="Local Header Keyword",documentation={value="Per script custom header"},codeSample=text,textEdit={insert=range,replace=range,newText=text}})
	end
	if not inline and string.sub("def",1,keywordLength)==keyword then
		local text=prefix.."def <"..name..">(value,headers,local_headers,global_functions,local_functions,env,returns,ast,index,script)\n"..indent.."--[[\n"..indent.."return \"Lol \"..(value or \"\")\n"..indent.."]]"
		table.insert(response.items,{label="def",kind=Enum.CompletionItemKind.Keyword,preselect=true,detail="Local Function Keyword",documentation={value="Per script custom function"},codeSample=text,textEdit={insert=range,replace=range,newText=text}})
	end
	if not inline and string.sub("def_func",1,keywordLength)==keyword then
		local text=prefix.."def_func <"..name..">(value,headers,local_headers,global_functions,local_functions,env,returns,ast,index,script)\n"..indent.."--[[\n"..indent.."return \"Lol \"..(value or \"\")\n"..indent.."]]"
		table.insert(response.items,{label="def_func",kind=Enum.CompletionItemKind.Keyword,preselect=true,detail="Local Function Keyword",documentation={value="Per script custom function"},codeSample=text,textEdit={insert=range,replace=range,newText=text}})
	end
	if string.sub("call",1,keywordLength)==keyword then
		local text=prefix.."call "
		table.insert(response.items,{label="call",kind=Enum.CompletionItemKind.Keyword,preselect=true,detail="Call Keyword",documentation={value="Run a macro without replacing source"},codeSample=if inline then "--[[#call<PublishHeader>(Name)]]" else "--#call<PublishHeader>(Name)",textEdit={insert=range,replace=range,newText=text}})
	end
	if string.sub("func",1,keywordLength)==keyword then
		local text=prefix.."func "
		table.insert(response.items,{label="func",kind=Enum.CompletionItemKind.Keyword,preselect=true,detail="Function Keyword",documentation={value="Sync up function field"},codeSample="--#func <MyFunction>(text)\n\t--Generated code\n\t--\\func",textEdit={insert=range,replace=range,newText=text}})
	end
	if not inline and string.sub("def_autocomplete",1,keywordLength)==keyword then
		local text=prefix.."def_autocomplete ".."<"..name..">(value,written,position,global_completers,local_completers)\n"..indent.."--[[\n"..indent.."return nil\n"..indent.."]]"
		table.insert(response.items,{label="def_autocomplete",kind=Enum.CompletionItemKind.Keyword,preselect=true,detail="Local AutoCompleter Keyword",documentation={value="Per script custom auto completer"},codeSample=text,textEdit={insert=range,replace=range,newText=text}})
	end
	if not inline and string.sub("def_linter",1,keywordLength)==keyword then
		local text=prefix.."def_linter ".."<"..name..">(text)\n"..indent.."--[[\n"..indent.."return nil\n"..indent.."]]"
		table.insert(response.items,{label="def_linter",kind=Enum.CompletionItemKind.Keyword,preselect=true,detail="Local Linter Keyword",documentation={value="Per script custom linter"},codeSample=text,textEdit={insert=range,replace=range,newText=text}})
	end
	return response
end

--analisys
local ProviderAnalysis:((LuaSourceContainer,ScriptDocument?,buffer,Definitions,Definitions,ScopeDefinitions,Diagnostics_Analysis_List)->())?=nil
local ScriptAnalysisFunctionCallback = function(req:Request_Analysis):Response_Analysis
	local target=req.script
	local diagnostics:Diagnostics_Analysis_List={}
	if not target then return {diagnostics=diagnostics} end
	local doc=FindScriptDocument(ScriptEditorService,target)
	local cached=if doc then AnalysisResponses[doc] else nil
	if cached then return cached end
	local ast:buffer,headers:Definitions,functions:Definitions
	local scopes:ScopeDefinitions
	local source:string?=nil
	if doc and AST_[doc] then ast,headers,functions=AST_[doc],Local_Headers[doc],Local_Functions[doc]
		scopes=DocumentScopes[doc]
	else source=GetEditorSource(ScriptEditorService,target);local _,_
		ast,headers,functions,_,_,scopes=ScanAST(source,1,1) end
	local headerNames=(if doc then ResolvedHeaders[doc] else nil) or ResolveDefinitions(headers)
	local functionNames=(if doc then ResolvedFunctions[doc] else nil) or ResolveDefinitions(functions,ast,7)
	if doc and AST_[doc] then ResolvedHeaders[doc],ResolvedFunctions[doc]=headerNames,functionNames end
	local lines={1}
	if source then
		local nextLine=string.find(source,"\n",1,true)
		while nextLine do table.insert(lines,nextLine+1);nextLine=string.find(source,"\n",nextLine+1,true) end
	end
	local ownedLine,ownedChar=0,0
	for p=4,4+(buffer.readu32(ast,0)-1)*25,25 do
		local kind=buffer.readu8(ast,p)
		if kind<5 then continue end
		local last=buffer.readu32(ast,p+13)
		if last>0 and (kind==6 or (kind==10 and scopes[((p-4)//25+1)*16+8]~=nil) or kind>=7 and functions[((p-4)//25+1)*2]~=nil) then continue end
		local first=buffer.readu32(ast,p+1)
		local open=buffer.readu32(ast,p+5)
		local content=buffer.readu32(ast,p+9)
		if first<ownedLine or first==ownedLine and open<ownedChar then continue end
		local message:string?=nil
		local severity=Enum.Severity.Warning
		local code="Syntax Error"
		local firstChar=open
		local lastChar=math.max(open+1,content)
		if (kind==7 or kind==11 or kind==12) and scopes[((p-4)//25+1)*16+4]==-1 then message="Macro calls do not accept separate linter bindings"
		elseif (kind==7 or kind==11 or kind==12) and scopes[((p-4)//25+1)*16+4]==0 then message="Unfinished macro argument list"
		elseif last==0 then message="Unterminated preprocessor directive"
		elseif kind~=12 and last==first and buffer.readu32(ast,p+17)==content and buffer.readu32(ast,p+21)==content then
			message="Closing directive has no matching opener"
		else
			ownedLine,ownedChar=last,buffer.readu32(ast,p+21)
			local marker:string
			local cachedMarker=scopes[((p-4)//25+1)*16+9]
			if type(cachedMarker)=="string" then marker=cachedMarker
			elseif source then marker=string.sub(source,lines[first]+open-1,lines[first]+content-2)
			else marker=GetText(doc::ScriptDocument,first,open,first,content) end
			local nameOffset=string.find(marker,"<",1,true) or 1
			--#func<Inline>(ReadName;source=marker;offset=nameOffset;first=nameStart;last=nameEnd)
			local _,nameStart=string.find(marker,"^[ \t]*<",nameOffset)
			local nameEnd:number?=nil
			if nameStart then
			 local nameStartDepth=1
			 local nameStartCursor=nameStart+1
			 while true do
			  local nameStartMark=string.find(marker,"[<>\r\n]",nameStartCursor)
			  if not nameStartMark then break end
			  local nameStartByte=string.byte(marker,nameStartMark)
			  if nameStartByte==60 then nameStartDepth+=1
			  elseif nameStartByte==62 then
			   nameStartDepth-=1
			   if nameStartDepth==0 then nameEnd=nameStartMark;break end
			  else break end
			  nameStartCursor=nameStartMark+1
			 end
			end
			--\func
			local key=if nameStart and nameEnd then string.sub(marker,nameStart+1,nameEnd-1) else nil
			local header=kind==5
			local localNames=if header then headerNames else functionNames
			local globalNames=if header then Header_List_Code else Function_List_Code
			if key and key~="" and not localNames[key] and globalNames[key]==nil then
				code=if header then "Header Missing" else "Function Missing"
				message=if header then "Header not found" else "Function not found"
				severity=Enum.Severity.Hint
				firstChar=open+(nameStart::number)
				lastChar=open+(nameEnd::number)-1
			end
		end
		if message then table.insert(diagnostics,{range={start={line=first,character=firstChar},["end"]={line=first,character=lastChar}},code=code,message=message,severity=severity}) end
	end
	local providerAnalysis=ProviderAnalysis
	if providerAnalysis and (not doc or not AnalysisWorkers[doc]) then
		--Only one provider pass may be in flight for an open document.
		local extra:Diagnostics_Analysis_List={}
		local worker=coroutine.create(function():()
			local success,reason=pcall(providerAnalysis,target,doc,ast,headers,functions,scopes,extra)
			if doc and AnalysisWorkers[doc]==coroutine.running() then
				if success and not AnalysisDirty[doc] then
					local complete=table.clone(diagnostics)
					table.move(extra,1,#extra,#complete+1,complete)
					AnalysisResponses[doc]={diagnostics=complete}
				end
				AnalysisWorkers[doc]=nil;AnalysisDirty[doc]=nil
			end
			if not success then warn("[Include] Script analysis failed: "..tostring(reason),target) end
		end)
		if doc and AST_[doc] then AnalysisWorkers[doc]=worker end
		local success,reason=coroutine.resume(worker)
		if not success then
			if doc then AnalysisWorkers[doc]=nil;AnalysisDirty[doc]=nil end
			warn("[Include] Script analysis failed: "..tostring(reason),target)
		elseif coroutine.status(worker)=="dead" then
			local complete=if doc then AnalysisResponses[doc] else nil
			if complete then return complete end
			table.move(extra,1,#extra,#diagnostics+1,diagnostics)
		end
	end
	return {diagnostics=diagnostics}
end


local AnalysisRegistered=false
local AnalysisCallbackEntry={"Include_YS_Analysis",5,ScriptAnalysisFunctionCallback}
local SetScriptAnalysis=function(enabled:boolean):()
	ScriptAnalisis_bool=enabled
	if enabled and not AnalysisRegistered then
		local success,reason=pcall(RegisterScriptAnalysisCallback,ScriptEditorService,"Include_YS_Analysis",5,ScriptAnalysisFunctionCallback)
		AnalysisRegistered=success
		if success then
			local callbacks=_G.ScriptAnalysisCallback
			if not callbacks then callbacks={};_G.ScriptAnalysisCallback=callbacks end
			table.insert(callbacks,AnalysisCallbackEntry)
		else warn("[Include] Script analysis registration failed: "..tostring(reason),script) end
	elseif not enabled and AnalysisRegistered then
		local callbacks=_G.ScriptAnalysisCallback
		if callbacks then
			local index=table.find(callbacks,AnalysisCallbackEntry)
			if index then table.remove(callbacks,index) end
		end
		DeregisterScriptAnalysisCallback(ScriptEditorService,"Include_YS_Analysis")
		AnalysisRegistered=false
	end
	ScriptAnalisis.Image=if AnalysisRegistered then "rbxassetid://109151099907737" else "rbxassetid://122176948949160"
end
Connect(ScriptAnalisis.MouseButton1Click,function():()
	if not AnalysisRegistered then
		local notify=LibraryChanged;if notify then notify() end
	end
	SetScriptAnalysis(not AnalysisRegistered)
end)
SetScriptAnalysis(ScriptAnalisis_bool)

--#header<SaveData>
--[====[if CanSaveSettings then
 local buff=Base64Encode(EncodingService,CompressBuffer(EncodingService,SerializeLibrary(),Enum.CompressionAlgorithm.Zstd))
 SetSetting(plugin,"Include_Plugin_YS",buffer.tostring(buff))
end]====]

local AutoSave_Function:()->()
local SaveThread:thread
AutoSave_Function = function():()
	SaveThread = task.delay(SaveDelay,AutoSave_Function)
	--#include<SaveData>
	if CanSaveSettings then
	 local buff=Base64Encode(EncodingService,CompressBuffer(EncodingService,SerializeLibrary(),Enum.CompressionAlgorithm.Zstd))
	 SetSetting(plugin,"Include_Plugin_YS",buffer.tostring(buff))
	end
	--\include
end
if AutoSave then
	SaveThread = task.delay(SaveDelay,AutoSave_Function)
end

do
	local SettingTab_Alive = false
	local cache_pos = table.create(255)::{UDim2}

	Connect(Settings.MouseButton1Click,function():()
		if SettingTab_Alive then return end
		SettingTab_Alive=true
		local Vector2_Zero_Half = Vector2.new(0,0.5)
		local UDim2_new0_10_1_i25 = UDim2.new(0,10,1,-25)
		local UDim2_new1_i65_0_5 = UDim2.new(1,-65,0,5)
		local UDim2_fromOffset10_20 = UDim2.fromOffset(10,20)
		local UDim2_fromOffset10_10 = UDim2.fromOffset(10,10)
		local UDim2_fromOffset_60_10 = UDim2.fromOffset(60,10)

		if not cache_pos[0] then
			for i=0,255 do cache_pos[i]=UDim2.fromScale(i/255,0.5) end
		end
		local Window,_Bar = CreateWindow("Settings")
		Once(Window.Destroying,function():()
			SettingTab_Alive=false
		end)
		local SliderPos = 0
		local SliderSize = 0


		local DragConnection:RBXScriptConnection?=nil
		Once(Window.Destroying,function():()
			if DragConnection then Disconnect(DragConnection) end
		end)

		--[Children] {
		local Slider = Instance.new("ImageButton") do
			Slider.AnchorPoint=Vector2_Zero_Half
			Slider.AutoButtonColor=false
			Slider.BackgroundColor3=BorderColor
			Slider.BorderSizePixel=0
			Slider.Position=UDim2_new0_10_1_i25
			Slider.Size=UDim2_new1_i65_0_5
			Slider.Parent=Window
		end
		Connect(GetPropertyChangedSignal(Slider,"AbsolutePosition"),function():()
			SliderPos = Slider.AbsolutePosition.X
		end)
		Connect(GetPropertyChangedSignal(Slider,"AbsoluteSize"),function():()
			SliderSize = Slider.AbsoluteSize.X
		end)
		--[Children] {
		local SliderHandle = Instance.new("ImageButton") do
			SliderHandle.AnchorPoint=Vector2_Half
			SliderHandle.AutoButtonColor=false
			SliderHandle.BackgroundColor3=Tab
			SliderHandle.BorderColor3=BorderColor
			SliderHandle.Position=UDim2.fromScale(SoundVolumeMult,0.5)
			SliderHandle.Size=UDim2_fromOffset10_20
			SliderHandle.Parent=Slider
			ImageButton_Hover(SliderHandle,"Volume Adjuster")
		end
		local MouseMoved = function(X:number):()
			local alpha = ((math.clamp((X - SliderPos) / SliderSize, 0, 1)*255)//1)
			SliderHandle.Position=cache_pos[alpha]
			SoundVolumeMult=alpha/255
		end
		local func_begin = function(input:InputObject):()
			if input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
			if DragConnection then Disconnect(DragConnection) end
			DragConnection = Connect(Main_MouseMoved,MouseMoved)
		end
		local func_end = function(input:InputObject):()
			if input.UserInputType~=Enum.UserInputType.MouseButton1 or input.UserInputState~=Enum.UserInputState.End then return end
			if DragConnection then Disconnect(DragConnection);DragConnection=nil end
		end
		Connect(Slider.InputBegan,func_begin)
		Connect(SliderHandle.InputBegan,func_begin)
		Connect(Slider.InputEnded,func_end)
		Connect(SliderHandle.InputEnded,func_end)


		--}
		local VolumeEnabledButton = Instance.new("ImageButton") do
			VolumeEnabledButton.AnchorPoint=Vector2.one
			VolumeEnabledButton.BackgroundTransparency=1
			VolumeEnabledButton.Position=UDim2_one
			VolumeEnabledButton.Size=UDim2_50
			VolumeEnabledButton.Parent=Window
			ImageButton_Hover(VolumeEnabledButton,"Volume Toggle")
		end
		if VolumeEnabled then
			VolumeEnabledButton.Image="rbxassetid://131950065573162"
		else
			VolumeEnabledButton.Image="rbxassetid://78966475852487"
		end
		Connect(VolumeEnabledButton.MouseButton1Click,function():()
			local v = not VolumeEnabled
			VolumeEnabled=v
			if v then
				VolumeEnabledButton.Image="rbxassetid://131950065573162"
				return
			else
				VolumeEnabledButton.Image="rbxassetid://78966475852487"
			end
		end)
		local AutoSave_Button = Instance.new("ImageButton") do
			AutoSave_Button.BackgroundTransparency=1
			AutoSave_Button.Position=UDim2_fromOffset10_10
			AutoSave_Button.Size=UDim2_50
			AutoSave_Button.Parent=Window
			ImageButton_Hover(AutoSave_Button,"Auto Save")
		end
		if AutoSave then
			AutoSave_Button.Image="rbxassetid://131950065573162"
		else
			AutoSave_Button.Image="rbxassetid://78966475852487"
		end
		Connect(AutoSave_Button.MouseButton1Click,function():()
			local v = not AutoSave
			AutoSave=v
			if v then
				SaveThread = task.delay(SaveDelay,AutoSave_Function)
				AutoSave_Button.Image="rbxassetid://131950065573162"
				return
			else
				task.cancel(SaveThread)
				AutoSave_Button.Image="rbxassetid://78966475852487"
			end
		end)
		local AutoSaveDelayBox = Instance.new("TextBox") do
			AutoSaveDelayBox.BackgroundTransparency=1
			AutoSaveDelayBox.ClipsDescendants=true
			AutoSaveDelayBox.ClearTextOnFocus=false
			AutoSaveDelayBox.FontFace=Font_
			AutoSaveDelayBox.Position=UDim2_fromOffset_60_10
			AutoSaveDelayBox.Size=UDim2_50
			AutoSaveDelayBox.Text=tostring(SaveDelay)
			AutoSaveDelayBox.TextColor3=Color3_Black
			AutoSaveDelayBox.TextSize=35
			AutoSaveDelayBox.Parent=Window
		end
		--}
		Connect(AutoSaveDelayBox.FocusLost,function():()
			local n = math.clamp((tonumber(AutoSaveDelayBox.Text) or 1)//1,1,256)
			SaveDelay = n
			AutoSaveDelayBox.Text=tostring(n)
			if AutoSave then
				task.cancel(SaveThread)
				SaveThread = task.delay(n,AutoSave_Function)
			end
		end)

	end)

end

local ImportLibrary = function(input:string|buffer,Merge:boolean,skipConflicts:boolean):boolean
	local applyPath=false
	local imported:JSON_Export?=nil
	local binary:buffer?=nil
	local delay:number,volume:number,syncPath:string
	local autoSave:boolean,analysis:boolean,volumeEnabled:boolean
	local firstByte=if type(input)=="string" then string.find(input,"%S") else 1
	if not firstByte then return false end
	if type(input)=="string" and string.byte(input,firstByte)==123 then
		local success,decoded,mask=pcall(ParseJSONLibrary,input)
		if not success then warn("[Include] Import failed: "..tostring(decoded));return false end
		imported=decoded
		if mask then Merge=true end
		delay,volume,syncPath=decoded.SaveDelay or SaveDelay,decoded.SoundVolumeMult or SoundVolumeMult,decoded.Path or Path_String
		autoSave=if decoded.AutoSave==nil then AutoSave else decoded.AutoSave
		analysis=if decoded.Analysis==nil then ScriptAnalisis_bool else decoded.Analysis
		volumeEnabled=if decoded.VolumeEnabled==nil then VolumeEnabled else decoded.VolumeEnabled
		applyPath=decoded.Path~=nil and (mask~=nil or not Merge)
	else
		if type(input)=="string" and string.find(input,"%s") then input=string.gsub(input,"%s","") end
		local success,buff,saveDelay,flags,soundVolume,importPath,mask=pcall(ReadBinaryLibrary,input,true)
		if not success then warn("[Include] Import failed: "..tostring(buff));return false end
		binary=buff
		if mask then Merge=true end
		local fields=mask or 1023
		delay=if bit32.btest(fields,1) then saveDelay else SaveDelay
		autoSave=if bit32.btest(fields,2) then bit32.btest(flags,1) else AutoSave
		analysis=if bit32.btest(fields,4) then bit32.btest(flags,2) else ScriptAnalisis_bool
		volumeEnabled=if bit32.btest(fields,8) then bit32.btest(flags,4) else VolumeEnabled
		volume=if bit32.btest(fields,16) then soundVolume else SoundVolumeMult
		syncPath=importPath
		applyPath=bit32.btest(fields,32) and (mask~=nil or not Merge)
	end
	if not Merge then table.clear(MacroCache) end
	if delay~=SaveDelay or autoSave~=AutoSave then
		if AutoSave then task.cancel(SaveThread) end
		SaveDelay=delay
		AutoSave=autoSave
		if AutoSave then SaveThread=task.delay(SaveDelay,AutoSave_Function) end
	end
	VolumeEnabled=volumeEnabled
	SoundVolumeMult=volume
	if analysis~=ScriptAnalisis_bool then SetScriptAnalysis(analysis) end
	if applyPath then
		Path_String=syncPath
		path.Text=Path_String
		IsValidPath=pcall(ParsePath_func,Path_String)
		path.TextColor3=if IsValidPath then BrightText else Color3_Red
		if not IsValidPath then Path_Parsed=def_tab end
	end
	SelectedHeader=nil
	SelectedHeader_string=nil
	if not Merge then
		skipConflicts=false
		for section=1,4 do
			local rows=LibraryRows[section]
			for _,row in rows do Destroy(row) end
			table.clear(rows)
		end
		for view in LibraryViews do Destroy(view) end
		table.clear(LibraryViews)
		table.clear(BrightText_Header_Labels)
		for kind=1,4 do table.clear(LibraryEditors[kind]);table.clear(LibrarySources[kind]);table.clear(LibraryLower[kind]);LibraryCount[kind]=0 end
	end
	local count=0
	if binary then
		local buff=binary
		--#func<LoadYSHDEntries>(import)
		local ptr=4
		local length=buffer.len(buff)
		while ptr<length do
			local opcode=buffer.readu8(buff,ptr)
			local family=bit32.rshift(opcode,5)
			ptr+=1
			local size:number
			if family<4 then size=bit32.lshift(1,family)
			elseif family==7 then size=0
			elseif family==4 then size=buffer.readu8(buff,ptr);ptr+=1
			elseif family==5 then size=buffer.readu16(buff,ptr);ptr+=2
			else size=buffer.readu32(buff,ptr);ptr+=4 end
			local ending=ptr+size
			local first=ptr
			ptr=ending
			if opcode<0xC1 or opcode>0xC4 then continue end
			local kind=opcode-0xC0
			local nameLength=buffer.readu8(buff,first)
			local name=buffer.readstring(buff,first+1,nameLength)
			count+=1
			local lower=LibraryLower[kind]
			local folded=string.lower(name)
			local old=lower[folded]
			if old then
			 if skipConflicts then continue end
			 local rows=LibraryRows[kind]
			 local row=rows[old]
			 BrightText_Header_Labels[row]=nil
			 Destroy(row)
			 local view=LibraryEditors[kind][old]
			 if view then Destroy(view) end
			 rows[old]=nil
			 LibrarySources[kind][old]=nil
			 lower[folded]=nil
			 LibraryCount[kind]-=1
			end
			RegisterHeader(name,buffer.readstring(buff,first+1+nameLength,ending-first-1-nameLength),kind)
		end
		--\func
	elseif imported then
		for kind=1,4 do
			local entries=if kind==1 then imported.Headers elseif kind==2 then imported.Functions elseif kind==3 then imported.AutoCompleters else imported.Linters
			if not entries then continue end
			count+=#entries
			for _,entry in entries do
				local name=entry.Title
				--#include<ReplaceLibraryEntry>
				local lower=LibraryLower[kind]
				local folded=string.lower(name)
				local old=lower[folded]
				if old then
				 if skipConflicts then continue end
				 local rows=LibraryRows[kind]
				 local row=rows[old]
				 BrightText_Header_Labels[row]=nil
				 Destroy(row)
				 local view=LibraryEditors[kind][old]
				 if view then Destroy(view) end
				 rows[old]=nil
				 LibrarySources[kind][old]=nil
				 lower[folded]=nil
				 LibraryCount[kind]-=1
				end
				--\include
				RegisterHeader(name,entry.Code,kind)
			end
		end
	end
	RefreshLibrary()
	if not Merge then CanSaveSettings=true end
	warn("[Include] Imported "..count.." library entries")
	return true
end
local CreateImportWindow = function():()
	PlaySound("rbxassetid://103866342467024",2)
	local Window,Bar=CreateWindow("Include: Import Data")
	Window.Size=UDim2.fromOffset(420,218)
	local Merge,SkipMerge_Conflict=true,true
	local Paste=TransferButton(Window,"Paste into Script",8,8,200,Import.Image)
	local Browse=TransferButton(Window,"Browse file",212,8,200,"rbxassetid://116737068396089")
	local mode=TransferButton(Window,"Merge + Skip",8,45,131,"rbxassetid://95977477286688")
	local overwrite=TransferButton(Window,"Merge + Overwrite",143,45,139,"rbxassetid://95977477286688")
	local replace=TransferButton(Window,"Replace all",286,45,126,"rbxassetid://93215350369553")
	local hint=Instance.new("TextLabel")
	hint.BackgroundColor3=BorderColor
	hint.TextColor3=BrightText
	hint.FontFace=Font_
	hint.TextSize=16
	hint.TextWrapped=true
	hint.Size=UDim2.fromOffset(404,89)
	hint.Position=UDim2.fromOffset(8,82)
	hint.ZIndex=10
	hint.Parent=Window
	local info=Instance.new("TextLabel")
	info.BackgroundTransparency=1
	info.TextColor3=DimmedText
	info.FontFace=Font_
	info.TextSize=15
	info.Text="YSHD / JSON  |  Partial libraries always merge."
	info.Position=UDim2.fromOffset(8,175)
	info.Size=UDim2.fromOffset(404,31)
	info.ZIndex=10
	info.Parent=Window
	local function choose(action:number):()
		Merge=action~=3
		SkipMerge_Conflict=action==1
		mode.BackgroundColor3=if action==1 then SelectionColor else Tab
		overwrite.BackgroundColor3=if action==2 then SelectionColor else Tab
		replace.BackgroundColor3=if action==3 then SelectionColor else Tab
		hint.Text=if action==1 then "Keep matching entries and add missing ones. Included settings apply. Paste a valid library to import immediately."
			elseif action==2 then "Update matching entries and keep others. Omitted settings stay as they are."
			else "Full backups replace the library and settings. Partial files only overwrite supplied entries and settings."
	end
	Connect(mode.MouseButton1Click,function():() choose(1) end)
	Connect(overwrite.MouseButton1Click,function():() choose(2) end)
	Connect(replace.MouseButton1Click,function():() choose(3) end)
	choose(1)
	local ImportScript:Script?=nil
	local openingImport=false
	Connect(Paste.MouseButton1Click,function():()
		if openingImport then return end
		openingImport=true
		local existing=ImportScript
		local editor=existing or Instance.new("Script")
		if not existing then
			editor.Name="Include: Import Data"
			editor.Archivable=false
			editor.Enabled=false
			editor.RunContext=Enum.RunContext.Plugin
			ImportScript=editor
			local document:ScriptDocument?=nil
			ImportEditors[editor]=function(opened:ScriptDocument):() document=opened end
			local changeConnection=Connect(ScriptEditorService.TextDocumentDidChange,function(changed:ScriptDocument):()
				if ImportScript~=editor or (changed~=document and changed:GetScript()~=editor) then return end
				if not ImportLibrary(GetText(changed),Merge,SkipMerge_Conflict) then hint.Text="Waiting for a complete, valid library. Check Output for details.";return end
				ImportScript=nil
				Destroy(editor)
				Destroy(Bar)
			end)
			local closeConnection=Connect(ScriptEditorService.TextDocumentDidClose,function(closed:ScriptDocument):()
				if ImportScript~=editor or (closed~=document and closed:GetScript()~=editor) then return end
				ImportScript=nil
				Destroy(editor)
			end)
			Once(editor.Destroying,function():()
				if ImportScript==editor then ImportScript=nil end
				ImportEditors[editor]=nil
				Disconnect(changeConnection)
				Disconnect(closeConnection)
			end)
			editor.Parent=game
		end
		local success,opened,reason=pcall(function():(boolean,string?)
			if not existing then
				UpdateSourceAsync(ScriptEditorService,editor,function():string return "" end)
				if ImportScript~=editor or not editor.Parent then return false,nil end
			end
			return OpenScriptDocumentAsync(ScriptEditorService,editor)
		end)
		openingImport=false
		if (success and opened) or ImportScript~=editor or not editor.Parent then return end
		if not existing then
			ImportScript=nil
			Destroy(editor)
		end
		warn("[Include] Unable to open the import document: "..tostring(if success then reason else opened))
	end)
	Once(Bar.Destroying,function():()
		local editor=ImportScript
		ImportScript=nil
		if editor then Destroy(editor) end
	end)
	Connect(Browse.MouseButton1Click,function():()
		local file = PromptImportFileAsync(StudioService,AllowedExtensions)
		if not file then return end
		if ImportLibrary(GetBinaryContents(file::File),Merge,SkipMerge_Conflict) then Destroy(Bar) else hint.Text="Import failed. Check Output and choose another file." end
	end)
end
Connect(Import.MouseButton1Click,CreateImportWindow);


--One provider factory keeps its private caches within Luau register limits.
local Unload = function():()
	if ProviderUnload then ProviderUnload() end
	Disconnect(ThemeChangeConnection)
	Disconnect(ResizeConnection)
	Disconnect(TokenChangeConnection)
	Disconnect(TokenOpenConnection)
	Disconnect(TokenCloseConnection)
	if AutoSave and SaveThread then task.cancel(SaveThread) end
	table.clear(DocumentMacros)
	table.clear(MacroCache)
	table.clear(AnalysisResponses);table.clear(AnalysisWorkers);table.clear(AnalysisDirty)
	table.clear(AST_);table.clear(PendingSelection)
	table.clear(DocumentScopes)
	table.clear(ResolvedHeaders)
	table.clear(ResolvedFunctions)
	table.clear(Local_Headers)
	table.clear(Local_Functions)
	if AnalysisRegistered then
		local callbacks=_G.ScriptAnalysisCallback
		if callbacks then
			local index=table.find(callbacks,AnalysisCallbackEntry)
			if index then table.remove(callbacks,index) end
		end
		DeregisterScriptAnalysisCallback(ScriptEditorService,"Include_YS_Analysis")
		AnalysisRegistered=false
	end
	local Destroy= Destroy
	for view in LibraryViews do Destroy(view) end
	table.clear(LibraryViews)
	for kind=1,4 do table.clear(LibraryEditors[kind]) end
	for editor in ImportEditors do Destroy(editor) end
	table.clear(ImportEditors)
	local export=ExportScript
	ExportScript=nil
	if export then Destroy(export) end
	Destroy(Widget)
	table.clear(ThemeCallbacks)
	Destroy(toolbar)
	--#include<SaveData>
	if CanSaveSettings then
	 local buff=Base64Encode(EncodingService,CompressBuffer(EncodingService,SerializeLibrary(),Enum.CompressionAlgorithm.Zstd))
	 SetSetting(plugin,"Include_Plugin_YS",buffer.tostring(buff))
	end
	--\include
end
;
(function():()
	--#header<ScrollbarArrow>
--[====[Connect(@arrow@.MouseEnter,function():() @arrow@.BackgroundColor3=hover end)
Connect(@arrow@.MouseLeave,function():() @arrow@.BackgroundColor3=normal;if heldArrow==@arrow@ then Stop() end end)
Connect(@arrow@.InputBegan,function(input:InputObject):()
 if input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
 Stop();heldArrow=@arrow@;Set(Headers_List.CanvasPosition.Y@step@)
 local elapsed=-0.25
 Capture(input,function(delta:number):()
  elapsed+=delta
  if elapsed>=0.07 then elapsed%=0.07;Set(Headers_List.CanvasPosition.Y@step@) end
 end)
end)]====]

	--Original library scrollbar appearance, synchronized with native wheel/touch scrolling.
	do
		local scrollbar=Instance.new("Frame")
		scrollbar.AnchorPoint=Vector2.xAxis
		scrollbar.BackgroundTransparency=1
		scrollbar.ClipsDescendants=true
		scrollbar.ZIndex=1
		local track=Instance.new("ImageButton")
		track.AutoButtonColor=false
		track.BorderSizePixel=1
		track.BorderMode=Enum.BorderMode.Outline
		track.ImageTransparency=1
		track.Position=UDim2.fromOffset(0,14)
		track.Parent=scrollbar
		local handle=Instance.new("ImageButton")
		handle.AutoButtonColor=false
		handle.BorderSizePixel=1
		handle.BorderMode=Enum.BorderMode.Middle
		handle.ImageTransparency=1
		handle.ZIndex=2
		handle.Parent=track
		local top=Instance.new("ImageButton")
		top.AutoButtonColor=false
		top.BorderSizePixel=1
		top.BorderMode=Enum.BorderMode.Middle
		top.Image="rbxassetid://107323324017183"
		top.Size=UDim2.fromOffset(14,14)
		top.Parent=scrollbar
		local bottom=Instance.new("ImageButton")
		bottom.AutoButtonColor=false
		bottom.BorderSizePixel=1
		bottom.BorderMode=Enum.BorderMode.Middle
		bottom.Image="rbxassetid://76128775374929"
		bottom.AnchorPoint=Vector2.one
		bottom.Position=UDim2.fromScale(1,1)
		bottom.Size=UDim2.fromOffset(14,14)
		bottom.Parent=scrollbar
		local borders={track,handle,top,bottom}
		local arrows={top,bottom}
		local normal:Color3
		local hover:Color3
		local over=false
		local dragging=false
		local heldArrow:ImageButton?=nil
		local maximum,travel=0,0
		local frameConnection:RBXScriptConnection?=nil
		local releaseConnection:RBXScriptConnection?=nil
		local Stop=function():()
			if frameConnection then Disconnect(frameConnection);frameConnection=nil end
			if releaseConnection then Disconnect(releaseConnection);releaseConnection=nil end
			dragging=false;heldArrow=nil
			handle.BackgroundColor3=if over then hover else normal
		end
		local Set=function(y:number):()
			local value=math.clamp(y,0,maximum)
			if value~=Headers_List.CanvasPosition.Y then Headers_List.CanvasPosition=Vector2.new(0,value) end
		end
		local Sync=function():()
			handle.Position=UDim2.fromOffset(0,if maximum>0 then math.clamp(Headers_List.CanvasPosition.Y,0,maximum)*travel/maximum else 0)
		end
		local Geometry=function():()
			local height=Headers_List.AbsoluteSize.Y
			local canvas=Headers_List.CanvasSize.Y.Offset
			maximum=math.max(0,canvas-height)
			local length=math.max(0,height-28)
			local thumb=if canvas>0 then math.min(length,math.max(math.min(14,length*0.5),length*height/canvas)) else length
			travel=math.max(0,length-thumb)
			scrollbar.Position=UDim2.new(1,0,Headers_List.Position.Y.Scale,Headers_List.Position.Y.Offset)
			scrollbar.Size=UDim2.new(0,14,Headers_List.Size.Y.Scale,Headers_List.Size.Y.Offset)
			scrollbar.Visible=maximum>0 and height>=28
			track.Size=UDim2.fromOffset(14,length)
			handle.Size=UDim2.fromOffset(14,thumb)
			if not scrollbar.Visible then Stop() end
			Set(Headers_List.CanvasPosition.Y)
			Sync()
		end
		local Theme=function(theme:StudioTheme):()
			normal=GetColor(theme,Enum.StudioStyleGuideColor.ScrollBar)
			hover=GetColor(theme,Enum.StudioStyleGuideColor.ScrollBar,Enum.StudioStyleGuideModifier.Hover)
			track.BackgroundColor3=GetColor(theme,Enum.StudioStyleGuideColor.ScrollBarBackground)
			for _,control in borders do control.BorderColor3=BorderColor end
			handle.BackgroundColor3=if over or dragging then hover else normal
			for _,arrow in arrows do arrow.BackgroundColor3=normal end
		end
		local Capture=function(input:InputObject,step:(number)->()):()
			releaseConnection=Connect(GetPropertyChangedSignal(input,"UserInputState"),function():()
				if input.UserInputState==Enum.UserInputState.End or input.UserInputState==Enum.UserInputState.Cancel then Stop() end
			end)
			frameConnection=Connect(DragFrame,step)
		end
		local Begin=function(input:InputObject,center:boolean):()
			if input.UserInputType~=Enum.UserInputType.MouseButton1 or maximum==0 or travel==0 then return end
			local y=GetRelativeMousePosition(Widget).Y-track.AbsolutePosition.Y
			local thumbY=handle.Position.Y.Offset
			if center and y>=thumbY and y<=thumbY+handle.Size.Y.Offset then return end
			Stop()
			local grab=if center then handle.Size.Y.Offset*0.5 else y-thumbY
			dragging=true;handle.BackgroundColor3=hover
			local Move=function():()
				if travel>0 then Set((GetRelativeMousePosition(Widget).Y-track.AbsolutePosition.Y-grab)*maximum/travel) end
			end
			Move()
			Capture(input,Move)
		end
		Connect(handle.InputBegan,function(input:InputObject):() Begin(input,false) end)
		Connect(track.InputBegan,function(input:InputObject):() Begin(input,true) end)
		Connect(handle.MouseEnter,function():() over=true;handle.BackgroundColor3=hover end)
		Connect(handle.MouseLeave,function():() over=false;if not dragging then handle.BackgroundColor3=normal end end)
		--#func<Inline>(ScrollbarArrow;arrow=top;step=-50)
		Connect(top.MouseEnter,function():() top.BackgroundColor3=hover end)
		Connect(top.MouseLeave,function():() top.BackgroundColor3=normal;if heldArrow==top then Stop() end end)
		Connect(top.InputBegan,function(input:InputObject):()
		 if input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
		 Stop();heldArrow=top;Set(Headers_List.CanvasPosition.Y-50)
		 local elapsed=-0.25
		 Capture(input,function(delta:number):()
		  elapsed+=delta
		  if elapsed>=0.07 then elapsed%=0.07;Set(Headers_List.CanvasPosition.Y-50) end
		 end)
		end)
		--\func
		--#func<Inline>(ScrollbarArrow;arrow=bottom;step=+50)
		Connect(bottom.MouseEnter,function():() bottom.BackgroundColor3=hover end)
		Connect(bottom.MouseLeave,function():() bottom.BackgroundColor3=normal;if heldArrow==bottom then Stop() end end)
		Connect(bottom.InputBegan,function(input:InputObject):()
		 if input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
		 Stop();heldArrow=bottom;Set(Headers_List.CanvasPosition.Y+50)
		 local elapsed=-0.25
		 Capture(input,function(delta:number):()
		  elapsed+=delta
		  if elapsed>=0.07 then elapsed%=0.07;Set(Headers_List.CanvasPosition.Y+50) end
		 end)
		end)
		--\func
		local connections={
			Connect(GetPropertyChangedSignal(Headers_List,"AbsolutePosition"),Geometry),
			Connect(GetPropertyChangedSignal(Headers_List,"AbsoluteSize"),Geometry),
			Connect(GetPropertyChangedSignal(Headers_List,"CanvasSize"),Geometry),
			Connect(GetPropertyChangedSignal(Headers_List,"CanvasPosition"),Sync),
			Connect(Widget.WindowFocusReleased,Stop),
		}
		table.insert(ThemeCallbacks,Theme)
		Once(scrollbar.Destroying,function():()
			local index=table.find(ThemeCallbacks,Theme)
			if index then table.remove(ThemeCallbacks,index) end
			Stop()
			for _,connection in connections do Disconnect(connection) end
		end)
		scrollbar.Parent=Main
		Theme(StudioTheme);Geometry()
	end

	type CompletionRows={{number|string}}
	type CompleterRun=(string?,string,number,{[string]:CompleterRun},{[string]:CompleterRun})->CompletionRows?
	type Completers={[string]:CompleterRun}
	type LinterRun=(string)->LintRows?
	type ProviderRun=CompleterRun|LinterRun
	type FlatLint={number|string|Enum.Severity}
--#header<ProviderEntry_struct>
--[====[[1] string Source
[2] ? ProviderRun? Run
[3] ? string? Issue]====]
--#header<LineEntry_struct>
--[====[[1] string Text
[2] {number} Starts]====]
--#header<LintEntry_struct>
--[====[[1] string Text
[2] string Code
[3] string Name
[4] number Owner
[5] number Revision
[6] StringMap Headers
[7] FlatLint Result]====]
	type ProviderRow={string|ProviderRun|nil}
	type ProviderSet={[string]:ProviderRow}
	type StringMap={[string]:string}
	type LineRecord={string|{number}}
	type LintRecord={string|number|StringMap|FlatLint}
	local globalProviders={{},{}}::{ProviderSet}
	local documentProviders={}::{[ScriptDocument]:{ProviderSet}}
	local definitionsSeen={}::{[ScriptDocument]:Definitions}
	local localCodes={}::{[ScriptDocument]:{{[string]:string}}}
	local scopesSeen={}::{[ScriptDocument]:ScopeDefinitions}
	local lineRecords={}::{[ScriptDocument]:{[number]:LineRecord}}
	local lintRecords={}::{[ScriptDocument]:{[number]:LintRecord}}
	local macroOrders={}::{[ScriptDocument]:{number}}
	local macroFunctionsSeen={}::{[ScriptDocument]:StringMap}
	local revision=0
	local EmptyValues={}::{[string]:string}

	--#header<DropDocument>
--[====[documentProviders[@document@]=nil;definitionsSeen[@document@]=nil;localCodes[@document@]=nil
lineRecords[@document@]=nil;scopesSeen[@document@]=nil;lintRecords[@document@]=nil
macroOrders[@document@]=nil;macroFunctionsSeen[@document@]=nil]====]
	local closeConnection=Connect(ScriptEditorService.TextDocumentDidClose,function(document:ScriptDocument):()
		--#func<Inline>(DropDocument;document=document)
		documentProviders[document]=nil;definitionsSeen[document]=nil;localCodes[document]=nil
		lineRecords[document]=nil;scopesSeen[document]=nil;lintRecords[document]=nil
		macroOrders[document]=nil;macroFunctionsSeen[document]=nil
		--\func
	end)
	LibraryChanged=function():()
		table.clear(SyncedMacroScopes)
		table.clear(AnalysisResponses)
		for document in AnalysisWorkers do AnalysisDirty[document]=true end
		revision+=1
		--#live<struct>&<struct>
		for kind=1,2 do
			local codes=LibrarySources[kind+2]
			local entries=globalProviders[kind]
			for name,entry in entries do
				local item--[[ProviderEntry]]=entry
				if codes[name]~=item--[[Source]][1]::string then entries[name]=nil end
			end
		end
		--\live
	end
	ProviderUnload=function():()
		Disconnect(closeConnection)
		table.clear(documentProviders);table.clear(globalProviders[1]);table.clear(globalProviders[2])
		table.clear(scopesSeen);table.clear(lineRecords);table.clear(lintRecords)
		table.clear(macroFunctionsSeen);table.clear(macroOrders);table.clear(definitionsSeen);table.clear(localCodes)
	end

	--#header<PruneScopes>
--[====[if scopesSeen[@document@]~=@scopes@ then
 scopesSeen[@document@]=@scopes@
 local starts=lineRecords[@document@]
 if starts then
  for ordinal,row in starts do
   local indexed--[[LineEntry]]=row
   if @scopes@[ordinal*16]~=indexed.Text then starts[ordinal]=nil end
  end
 end
 local saved=lintRecords[@document@]
 if saved then
  for ordinal,row in saved do
   local lint--[[LintEntry]]=row
   if ordinal>0 and @scopes@[ordinal*16]~=lint.Text then saved[ordinal]=nil end
  end
 end
end]====]
	--#header<GetCodes>
--[====[if @document@ and definitionsSeen[@document@]==@definitions@ then
 @codes@=localCodes[@document@]
else
 @codes@={ResolveDefinitions(@definitions@,@ast@,8),ResolveDefinitions(@definitions@,@ast@,9)}
 if @document@ and AST_[@document@] then
  definitionsSeen[@document@]=@definitions@;localCodes[@document@]=@codes@
  local providers=documentProviders[@document@]
  if providers then
   for section=1,2 do
    local entries=providers[section]
    local current=@codes@[section]
    for key,entry in entries do
     local saved--[[ProviderEntry]]=entry
     if current[key]~=saved.Source then entries[key]=nil end
    end
   end
  end
 end
end]====]
	--#header<GetProvider>
--[====[local @run@:ProviderRun?=nil
local @problem@:string?=nil
local @run@LocalSource=@codes@[@kind@][@name@]
local @run@Source=@run@LocalSource or LibrarySources[@kind@+2][@name@]
local @code@:string=@run@Source or ""
if not @run@Source then
 @problem@="Provider not found"
else
 local owner=if @run@LocalSource and @document@ and AST_[@document@] then @document@ else nil
 local cacheable=not @run@LocalSource or owner~=nil
 local providers=globalProviders[@kind@]
 if owner then
  local sets=documentProviders[owner]
  if not sets then sets={{},{}};documentProviders[owner]=sets end
  providers=sets[@kind@]
 end
 local providerHit--[[ProviderEntry]]=if cacheable then providers[@name@] else nil
 if providerHit and providerHit.Source==@code@ then
  @run@=providerHit.Run
  @problem@=providerHit.Issue
 else
  local providerModule=Instance.new("ModuleScript")
  providerModule.Name=(if @kind@==1 then "Include auto completer: " else "Include linter: ")..@name@
  providerModule.Archivable=false
  providerModule.Parent=script
  local success,result=pcall(UpdateSourceAsync,ScriptEditorService,providerModule,function():string
   return if @run@LocalSource then "--!optimize 2\n"..@code@ else @code@
  end)
  if success then success,result=pcall(require,providerModule) end
  Destroy(providerModule)
  if not success then @problem@=(if type(result)=="string" then result::string elseif type(result)=="number" or type(result)=="boolean" or type(result)=="nil" then tostring(result) else "Non-string error ("..type(result)..")")
  elseif type(result)~="function" then @problem@="Provider must return a function"
  else @run@=result::ProviderRun end
  if cacheable and (not owner or AST_[owner]) then
   local compiledProvider--[[ProviderEntry]]:ProviderRow={Source=@code@,Run=@run@,Issue=@problem@}
   providers[@name@]=compiledProvider
  end
 end
end]====]
	--#header<CompleterNamespace>
--[====[local @namespace@Sources=@sources@
local @namespace@Codes=@codes@
local @namespace@:Completers={}
for helperName in @namespace@Sources do
 @namespace@[helperName]=function(configValue,inputText,inputPosition,globalNamespace,localNamespace)
local helperRun:ProviderRun?=nil
local helperProblem:string?=nil
local helperRunLocalSource=@namespace@Codes[1][helperName]
local helperRunSource=helperRunLocalSource or LibrarySources[1+2][helperName]
local helperCode:string=helperRunSource or ""
if not helperRunSource then
 helperProblem="Provider not found"
else
 local owner=if helperRunLocalSource and @document@ and AST_[@document@] then @document@ else nil
 local cacheable=not helperRunLocalSource or owner~=nil
 local providers=globalProviders[1]
 if owner then
  local sets=documentProviders[owner]
  if not sets then sets={{},{}};documentProviders[owner]=sets end
  providers=sets[1]
 end
 local providerHit--[[ProviderEntry]]=if cacheable then providers[helperName] else nil
 if providerHit and providerHit.Source==helperCode then
  helperRun=providerHit.Run
  helperProblem=providerHit.Issue
 else
  local providerModule=Instance.new("ModuleScript")
  providerModule.Name=(if 1==1 then "Include auto completer: " else "Include linter: ")..helperName
  providerModule.Archivable=false
  providerModule.Parent=script
  local success,result=pcall(UpdateSourceAsync,ScriptEditorService,providerModule,function():string
   return if helperRunLocalSource then "--!optimize 2\n"..helperCode else helperCode
  end)
  if success then success,result=pcall(require,providerModule) end
  Destroy(providerModule)
  if not success then helperProblem=(if type(result)=="string" then result::string elseif type(result)=="number" or type(result)=="boolean" or type(result)=="nil" then tostring(result) else "Non-string error ("..type(result)..")")
  elseif type(result)~="function" then helperProblem="Provider must return a function"
  else helperRun=result::ProviderRun end
  if cacheable and (not owner or AST_[owner]) then
   local compiledProvider--[[ProviderEntry]]:ProviderRow={Source=helperCode,Run=helperRun,Issue=helperProblem}
   providers[helperName]=compiledProvider
  end
 end
end
  if not helperRun then error(helperProblem or "Completer not found",0) end
  local success,result=pcall(helperRun::CompleterRun,configValue,inputText,inputPosition,globalNamespace,localNamespace)
  if not success then error((if type(result)=="string" then result::string elseif type(result)=="number" or type(result)=="boolean" or type(result)=="nil" then tostring(result) else "Non-string error ("..type(result)..")"),0) end
  return result
 end
end]====]
	--#header<LinesFor>
--[====[local @lines@:{number}
local indexedLines=if @document@ then lineRecords[@document@] else nil
local lineHit--[[LineEntry]]=if indexedLines then indexedLines[@ordinal@] else nil
if lineHit and lineHit.Text==@text@ then
 @lines@=lineHit.Starts
else
 @lines@={1}
 local nextLine=string.find(@text@,"\n",1,true)
 while nextLine do table.insert(@lines@,nextLine+1);nextLine=string.find(@text@,"\n",nextLine+1,true) end
 if @document@ and AST_[@document@] then
  if not indexedLines then indexedLines={};lineRecords[@document@]=indexedLines end
  local freshLines--[[LineEntry]]:LineRecord={Text=@text@,Starts=@lines@}
  (indexedLines::{[number]:LineRecord})[@ordinal@]=freshLines
 end
end]====]
	--#header<Locate>
--[====[local @line@Lower,@line@Upper=1,#@lines@
while @line@Lower<@line@Upper do
 local middle=(@line@Lower+@line@Upper+1)//2
 if @lines@[middle]<=@index@ then @line@Lower=middle else @line@Upper=middle-1 end
end
local @line@=@baseLine@+@line@Lower-1
local @character@=@index@-@lines@[@line@Lower]+1+(if @line@Lower==1 then @baseCharacter@-1 else 0)]====]
	--#header<PackLint>
--[====[local @result@:FlatLint=if @rows@ then table.create(#@rows@*4)::FlatLint else {}
if @rows@ then
 for i=1,#@rows@ do
  local row=@rows@[i]
  local index=(i-1)*4
  @result@[index+1]=row[1]
  @result@[index+2]=row[2]
  @result@[index+3]=row[3]
  @result@[index+4]=(row[4]::string?) or "Diagnostic from <"..@name@..">"
 end
end]====]

	--#header<StoreLint>
--[====[local savedLint=lintRecords[@document@]
if not savedLint then savedLint={};lintRecords[@document@]=savedLint end
local stored--[[LintEntry]]:LintRecord={Text=@text@,Code=@code@,Name=@name@,Owner=@owner@,Revision=revision,Headers=@dependency@,Result=@result@}
savedLint[@ordinal@]=stored]====]
	MacroReport=function(document:ScriptDocument,ordinal:number,macroIndex:number,name:string,text:string,code:string,headers:{[string]:string},rows:LintRows?):()
		local scopes=DocumentScopes[document]
		if ordinal==0 then
			if not AST_[document] or not scopes then return end
			local order={}::{number}
			for i=1,buffer.readu32(AST_[document],0) do
				if scopes[i*16+4]==1 and scopes[i*16+8]~="" then table.insert(order,scopes[i*16+5]::number) end
			end
			local previous=macroOrders[document]
			local rowsByIndex=lintRecords[document]
			if previous and rowsByIndex then for i=macroIndex+1,#previous do rowsByIndex[-i]=nil end end
			if scopes[0]==2 then scopes[0]=1 end
			macroOrders[document]=order;macroFunctionsSeen[document]=ResolvedFunctions[document]
			return
		end
		if not AST_[document] or not scopes or scopes[ordinal*16]~=text or scopes[ordinal*16+8]~=name then return end
		--#func<Inline>(PackLint;rows=rows;name=name;result=clean)
		local clean:FlatLint=if rows then table.create(#rows*4)::FlatLint else {}
		if rows then
		 for i=1,#rows do
		  local row=rows[i]
		  local index=(i-1)*4
		  clean[index+1]=row[1]
		  clean[index+2]=row[2]
		  clean[index+3]=row[3]
		  clean[index+4]=(row[4]::string?) or "Diagnostic from <"..name..">"
		 end
		end
		--\func
		--#func<Inline>(StoreLint;document=document;ordinal=(-macroIndex);text=text;code=code;name=name;dependency=headers;owner=(if ResolvedFunctions[document] and ResolvedFunctions[document][name]~=nil then 1 else 0);result=clean)
		local savedLint=lintRecords[document]
		if not savedLint then savedLint={};lintRecords[document]=savedLint end
		local stored--[[LintEntry]]:LintRecord={--[[Text]][1]=text,--[[Code]][2]=code,--[[Name]][3]=name,--[[Owner]][4]=(if ResolvedFunctions[document] and ResolvedFunctions[document][name]~=nil then 1 else 0),--[[Revision]][5]=revision,--[[Headers]][6]=headers,--[[Result]][7]=clean}
		savedLint[(-macroIndex)]=stored
		--\func
	end
	--#header<AppendLint>
--[====[for index=1,#@result@,4 do
 local firstLineLower,firstLineUpper=1,#@lines@
 while firstLineLower<firstLineUpper do
  local middle=(firstLineLower+firstLineUpper+1)//2
  if @lines@[middle]<=(@result@[index]::number) then firstLineLower=middle else firstLineUpper=middle-1 end
 end
 local firstLine=@baseLine@+firstLineLower-1
 local firstCharacter=(@result@[index]::number)-@lines@[firstLineLower]+1+(if firstLineLower==1 then @baseCharacter@-1 else 0)
 local lastLineLower,lastLineUpper=1,#@lines@
 while lastLineLower<lastLineUpper do
  local middle=(lastLineLower+lastLineUpper+1)//2
  if @lines@[middle]<=((@result@[index+1]::number)+1) then lastLineLower=middle else lastLineUpper=middle-1 end
 end
 local lastLine=@baseLine@+lastLineLower-1
 local lastCharacter=((@result@[index+1]::number)+1)-@lines@[lastLineLower]+1+(if lastLineLower==1 then @baseCharacter@-1 else 0)
 table.insert(@diagnostics@,{range={start={line=firstLine,character=firstCharacter},["end"]={line=lastLine,character=lastCharacter}},severity=@result@[index+2]::Enum.Severity,message=@result@[index+3]::string,code=@name@})
end]====]
	--#header<BasePosition>
--[====[local @line@Token=4+(@ordinal@-1)*25
local @line@Delta=@scopes@[@ordinal@*16+6]::number
local @line@=buffer.readu32(@ast@,@line@Token+1)+@line@Delta
local @character@=(@scopes@[@ordinal@*16+7]::number)+(if @line@Delta==0 then buffer.readu32(@ast@,@line@Token+5) else 0)]====]
	--#header<MissingBinding>
--[====[local bindingP=4+(@ordinal@-1)*25
local bindingDelta=@scopes@[@ordinal@*16+10+@kind@*2]::number? or 0
local bindingColumn=@scopes@[@ordinal@*16+11+@kind@*2]::number? or 0
local bindingCharacter=bindingColumn+(if bindingDelta==0 then buffer.readu32(@ast@,bindingP+5) else 0)
local bindingLine=buffer.readu32(@ast@,bindingP+1)+bindingDelta
table.insert(@diagnostics@,{range={start={line=bindingLine,character=bindingCharacter},["end"]={line=bindingLine,character=bindingCharacter+#@name@}},severity=@severity@,message=@message@,code=if @kind@==1 then "AutoCompleter" else "Linter"})]====]
	ProviderComplete=function(request:Request,response:Response,ast:buffer,document:ScriptDocument,before:string,line:string):boolean
		local scopes=DocumentScopes[document]
		if not scopes then return false end
		--#func<Inline>(PruneScopes;document=document;scopes=scopes)
		if scopesSeen[document]~=scopes then
		 scopesSeen[document]=scopes
		 local starts=lineRecords[document]
		 if starts then
		  for ordinal,row in starts do
		   local indexed--[[LineEntry]]=row
		   if scopes[ordinal*16]~=indexed--[[Text]][1]::string then starts[ordinal]=nil end
		  end
		 end
		 local saved=lintRecords[document]
		 if saved then
		  for ordinal,row in saved do
		   local lint--[[LintEntry]]=row
		   if ordinal>0 and scopes[ordinal*16]~=lint--[[Text]][1]::string then saved[ordinal]=nil end
		  end
		 end
		end
		--\func
		local definitions=Local_Functions[document]
		local codes:{{[string]:string}}
		local hasCodes=false
		for slot,value in scopes do
			if slot%16~=0 or scopes[slot+5]~=1 then continue end
			local ordinal=slot//16
			local p=4+(ordinal-1)*25
			local first=buffer.readu32(ast,p+1)
			local last=buffer.readu32(ast,p+13)
			if request.position.line<first or last>0 and request.position.line>last then continue end
			local text=value::string
			--#func<Inline>(BasePosition;line=baseLine;character=baseCharacter;ast=ast;ordinal=ordinal;scopes=scopes)
			local baseLineToken=4+(ordinal-1)*25
			local baseLineDelta=scopes[ordinal*16+6]::number
			local baseLine=buffer.readu32(ast,baseLineToken+1)+baseLineDelta
			local baseCharacter=(scopes[ordinal*16+7]::number)+(if baseLineDelta==0 then buffer.readu32(ast,baseLineToken+5) else 0)
			--\func
			if request.position.line<baseLine then continue end
			--#func<Inline>(LinesFor;document=document;ordinal=ordinal;text=text;lines=lines)
			local lines:{number}
			local indexedLines=if document then lineRecords[document] else nil
			local lineHit--[[LineEntry]]=if indexedLines then indexedLines[ordinal] else nil
			if lineHit and lineHit--[[Text]][1]::string==text then
			 lines=lineHit--[[Starts]][2]::{number}
			else
			 lines={1}
			 local nextLine=string.find(text,"\n",1,true)
			 while nextLine do table.insert(lines,nextLine+1);nextLine=string.find(text,"\n",nextLine+1,true) end
			 if document and AST_[document] then
			  if not indexedLines then indexedLines={};lineRecords[document]=indexedLines end
			  local freshLines--[[LineEntry]]:LineRecord={--[[Text]][1]=text,--[[Starts]][2]=lines}
			  (indexedLines::{[number]:LineRecord})[ordinal]=freshLines
			 end
			end
			--\func
			local localLine=request.position.line-baseLine+1
			local column=if localLine==1 then baseCharacter else 1
			if localLine>#lines then continue end
			local name=scopes[slot+2]
			if type(name)=="string" and name~="" and request.position.character>=column then
				local start=lines[localLine]
				local following=lines[localLine+1]
				local finish=if following then following-2 else #text
				if following and string.byte(text,finish)==13 and string.byte(line,-1)~=13 then finish-=1 end
				local after=column+finish-start+1
				local kind=buffer.readu8(ast,p)
				--Only the caret line can differ during a pending keystroke.
				if following then
					if #line+1~=after or string.sub(line,column)~=string.sub(text,start,finish) then
						text=string.sub(text,1,start-1)..string.sub(line,column)..string.sub(text,finish+1)
						local delta=#line+1-after
						if delta~=0 then
							lines=table.clone(lines)
							for i=localLine+1,#lines do lines[i]+=delta end
						end
					end
				elseif last==0 and request.position.character>after or last>0 and string.byte(line,after)~=(if kind==7 or kind==12 then 41 elseif kind==6 then 93 else 45) or string.sub(line,column,after-1)~=string.sub(text,start,finish) then
					if (kind==7 or kind==12) and localLine==1 then
						local close=MacroArgumentEnd(line,column-1,nil)
						text=string.sub(line,column,if close then close-1 else #line)
					else
						--A shifted closer needs its owning directive's lexical context.
						local open=buffer.readu32(ast,p+5)
						local raw=if first==request.position.line then string.sub(line,open) else GetText(document,first,open,request.position.line,#line+1)
						local _,_,_,_,_,fresh=ScanAST(raw,1,1)
						local body=fresh[16]
						if type(body)~="string" or fresh[18]~=name then continue end
						text=body
					end
				end
			end
			local cursor=lines[localLine]+request.position.character-column
			if cursor<1 or cursor>#text+1 then continue end
			if cursor==1 and first==request.position.line and string.sub(before,-3)=="&<>" then continue end
			if type(name)~="string" or name=="" then return true end
			if not hasCodes then
				--#func<Inline>(GetCodes;document=document;ast=ast;definitions=definitions;codes=codes)
				if document and definitionsSeen[document]==definitions then
				 codes=localCodes[document]
				else
				 codes={ResolveDefinitions(definitions,ast,8),ResolveDefinitions(definitions,ast,9)}
				 if document and AST_[document] then
				  definitionsSeen[document]=definitions;localCodes[document]=codes
				  local providers=documentProviders[document]
				  if providers then
				   for section=1,2 do
				    local entries=providers[section]
				    local current=codes[section]
				    for key,entry in entries do
				     local saved--[[ProviderEntry]]=entry
				     if current[key]~=saved--[[Source]][1]::string then entries[key]=nil end
				    end
				   end
				  end
				 end
				end
				--\func
				hasCodes=true
			end
			--#func<Inline>(GetProvider;run=run;problem=_failure;code=_providerCode;kind=1;name=name;document=document;codes=codes)
			local run:ProviderRun?=nil
			local _failure:string?=nil
			local runLocalSource=codes[1][name]
			local runSource=runLocalSource or LibrarySources[1+2][name]
			local _providerCode:string=runSource or ""
			if not runSource then
			 _failure="Provider not found"
			else
			 local owner=if runLocalSource and document and AST_[document] then document else nil
			 local cacheable=not runLocalSource or owner~=nil
			 local providers=globalProviders[1]
			 if owner then
			  local sets=documentProviders[owner]
			  if not sets then sets={{},{}};documentProviders[owner]=sets end
			  providers=sets[1]
			 end
			 local providerHit--[[ProviderEntry]]=if cacheable then providers[name] else nil
			 if providerHit and providerHit--[[Source]][1]::string==_providerCode then
			  run=providerHit--[[Run]][2]::ProviderRun?
			  _failure=providerHit--[[Issue]][3]::string?
			 else
			  local providerModule=Instance.new("ModuleScript")
			  providerModule.Name=(if 1==1 then "Include auto completer: " else "Include linter: ")..name
			  providerModule.Archivable=false
			  providerModule.Parent=script
			  local success,result=pcall(UpdateSourceAsync,ScriptEditorService,providerModule,function():string
			   return if runLocalSource then "--!optimize 2\n".._providerCode else _providerCode
			  end)
			  if success then success,result=pcall(require,providerModule) end
			  Destroy(providerModule)
			  if not success then _failure=(if type(result)=="string" then result::string elseif type(result)=="number" or type(result)=="boolean" or type(result)=="nil" then tostring(result) else "Non-string error ("..type(result)..")")
			  elseif type(result)~="function" then _failure="Provider must return a function"
			  else run=result::ProviderRun end
			  if cacheable and (not owner or AST_[owner]) then
			   local compiledProvider--[[ProviderEntry]]:ProviderRow={--[[Source]][1]=_providerCode,--[[Run]][2]=run,--[[Issue]][3]=_failure}
			   providers[name]=compiledProvider
			  end
			 end
			end
			--\func
			if not run then return true end
			if scopes[slot+11]==0 then return true end
			--#func<Inline>(CompleterNamespace;namespace=globalCompleters;sources=LibrarySources[3];document=document;codes={EmptyValues,EmptyValues})
			local globalCompletersSources=LibrarySources[3]
			local globalCompletersCodes={EmptyValues,EmptyValues}
			local globalCompleters:Completers={}
			for helperName in globalCompletersSources do
			 globalCompleters[helperName]=function(configValue,inputText,inputPosition,globalNamespace,localNamespace)
			local helperRun:ProviderRun?=nil
			local helperProblem:string?=nil
			local helperRunLocalSource=globalCompletersCodes[1][helperName]
			local helperRunSource=helperRunLocalSource or LibrarySources[1+2][helperName]
			local helperCode:string=helperRunSource or ""
			if not helperRunSource then
			 helperProblem="Provider not found"
			else
			 local owner=if helperRunLocalSource and document and AST_[document] then document else nil
			 local cacheable=not helperRunLocalSource or owner~=nil
			 local providers=globalProviders[1]
			 if owner then
			  local sets=documentProviders[owner]
			  if not sets then sets={{},{}};documentProviders[owner]=sets end
			  providers=sets[1]
			 end
			 local providerHit--[[ProviderEntry]]=if cacheable then providers[helperName] else nil
			 if providerHit and providerHit--[[Source]][1]::string==helperCode then
			  helperRun=providerHit--[[Run]][2]::ProviderRun?
			  helperProblem=providerHit--[[Issue]][3]::string?
			 else
			  local providerModule=Instance.new("ModuleScript")
			  providerModule.Name=(if 1==1 then "Include auto completer: " else "Include linter: ")..helperName
			  providerModule.Archivable=false
			  providerModule.Parent=script
			  local success,result=pcall(UpdateSourceAsync,ScriptEditorService,providerModule,function():string
			   return if helperRunLocalSource then "--!optimize 2\n"..helperCode else helperCode
			  end)
			  if success then success,result=pcall(require,providerModule) end
			  Destroy(providerModule)
			  if not success then helperProblem=(if type(result)=="string" then result::string elseif type(result)=="number" or type(result)=="boolean" or type(result)=="nil" then tostring(result) else "Non-string error ("..type(result)..")")
			  elseif type(result)~="function" then helperProblem="Provider must return a function"
			  else helperRun=result::ProviderRun end
			  if cacheable and (not owner or AST_[owner]) then
			   local compiledProvider--[[ProviderEntry]]:ProviderRow={--[[Source]][1]=helperCode,--[[Run]][2]=helperRun,--[[Issue]][3]=helperProblem}
			   providers[helperName]=compiledProvider
			  end
			 end
			end
			  if not helperRun then error(helperProblem or "Completer not found",0) end
			  local success,result=pcall(helperRun::CompleterRun,configValue,inputText,inputPosition,globalNamespace,localNamespace)
			  if not success then error((if type(result)=="string" then result::string elseif type(result)=="number" or type(result)=="boolean" or type(result)=="nil" then tostring(result) else "Non-string error ("..type(result)..")"),0) end
			  return result
			 end
			end
			--\func
			--#func<Inline>(CompleterNamespace;namespace=localCompleters;sources=codes[1];document=document;codes=codes)
			local localCompletersSources=codes[1]
			local localCompletersCodes=codes
			local localCompleters:Completers={}
			for helperName in localCompletersSources do
			 localCompleters[helperName]=function(configValue,inputText,inputPosition,globalNamespace,localNamespace)
			local helperRun:ProviderRun?=nil
			local helperProblem:string?=nil
			local helperRunLocalSource=localCompletersCodes[1][helperName]
			local helperRunSource=helperRunLocalSource or LibrarySources[1+2][helperName]
			local helperCode:string=helperRunSource or ""
			if not helperRunSource then
			 helperProblem="Provider not found"
			else
			 local owner=if helperRunLocalSource and document and AST_[document] then document else nil
			 local cacheable=not helperRunLocalSource or owner~=nil
			 local providers=globalProviders[1]
			 if owner then
			  local sets=documentProviders[owner]
			  if not sets then sets={{},{}};documentProviders[owner]=sets end
			  providers=sets[1]
			 end
			 local providerHit--[[ProviderEntry]]=if cacheable then providers[helperName] else nil
			 if providerHit and providerHit--[[Source]][1]::string==helperCode then
			  helperRun=providerHit--[[Run]][2]::ProviderRun?
			  helperProblem=providerHit--[[Issue]][3]::string?
			 else
			  local providerModule=Instance.new("ModuleScript")
			  providerModule.Name=(if 1==1 then "Include auto completer: " else "Include linter: ")..helperName
			  providerModule.Archivable=false
			  providerModule.Parent=script
			  local success,result=pcall(UpdateSourceAsync,ScriptEditorService,providerModule,function():string
			   return if helperRunLocalSource then "--!optimize 2\n"..helperCode else helperCode
			  end)
			  if success then success,result=pcall(require,providerModule) end
			  Destroy(providerModule)
			  if not success then helperProblem=(if type(result)=="string" then result::string elseif type(result)=="number" or type(result)=="boolean" or type(result)=="nil" then tostring(result) else "Non-string error ("..type(result)..")")
			  elseif type(result)~="function" then helperProblem="Provider must return a function"
			  else helperRun=result::ProviderRun end
			  if cacheable and (not owner or AST_[owner]) then
			   local compiledProvider--[[ProviderEntry]]:ProviderRow={--[[Source]][1]=helperCode,--[[Run]][2]=helperRun,--[[Issue]][3]=helperProblem}
			   providers[helperName]=compiledProvider
			  end
			 end
			end
			  if not helperRun then error(helperProblem or "Completer not found",0) end
			  local success,result=pcall(helperRun::CompleterRun,configValue,inputText,inputPosition,globalNamespace,localNamespace)
			  if not success then error((if type(result)=="string" then result::string elseif type(result)=="number" or type(result)=="boolean" or type(result)=="nil" then tostring(result) else "Non-string error ("..type(result)..")"),0) end
			  return result
			 end
			end
			--\func
			local success,rows=pcall(run::CompleterRun,scopes[slot+10]::string?,text,cursor,globalCompleters,localCompleters)
			if not success then
				local target=request.textDocument.script or document:GetScript()
				warn("[Include] AutoCompleter <"..name..">: "..(if type(rows)=="string" then rows::string elseif type(rows)=="number" or type(rows)=="boolean" or type(rows)=="nil" then tostring(rows) else "Non-string error ("..type(rows)..")"),target or "Command Bar")
				return true
			end
			if not rows then return true end
			for i=1,#rows do
				local row=rows[i]
				local from,to,replacement=row[1]::number,row[2]::number,row[3]::string
				--#func<Inline>(Locate;line=firstLine;character=firstCharacter;index=(from::number);lines=lines;baseLine=baseLine;baseCharacter=baseCharacter)
				local firstLineLower,firstLineUpper=1,#lines
				while firstLineLower<firstLineUpper do
				 local middle=(firstLineLower+firstLineUpper+1)//2
				 if lines[middle]<=(from::number) then firstLineLower=middle else firstLineUpper=middle-1 end
				end
				local firstLine=baseLine+firstLineLower-1
				local firstCharacter=(from::number)-lines[firstLineLower]+1+(if firstLineLower==1 then baseCharacter-1 else 0)
				--\func
				--#func<Inline>(Locate;line=lastLine;character=lastCharacter;index=((to::number)+1);lines=lines;baseLine=baseLine;baseCharacter=baseCharacter)
				local lastLineLower,lastLineUpper=1,#lines
				while lastLineLower<lastLineUpper do
				 local middle=(lastLineLower+lastLineUpper+1)//2
				 if lines[middle]<=((to::number)+1) then lastLineLower=middle else lastLineUpper=middle-1 end
				end
				local lastLine=baseLine+lastLineLower-1
				local lastCharacter=((to::number)+1)-lines[lastLineLower]+1+(if lastLineLower==1 then baseCharacter-1 else 0)
				--\func
				local range={start={line=firstLine,character=firstCharacter},["end"]={line=lastLine,character=lastCharacter}}
				local label=(row[4]::string?) or replacement
				table.insert(response.items,{label=label,kind=Enum.CompletionItemKind.Value,detail="AutoCompleter",documentation={value=(if codes[1][name] then "(local) " else "(global) ")..name.." completer"},codeSample=replacement,textEdit={insert=range,replace=range,newText=replacement}})
			end
			return true
		end
		--Metadata name completion is restricted to real directive markers.
		local comment=string.find(before,"%-%-#") or string.find(before,"%-%-%[=*%[#")
		local owner,shift=0,0
		if not comment and string.find(before,"&<",1,true) then
			--A multiline #func can bind its provider on the argument's closing line.
			for p=4,4+(buffer.readu32(ast,0)-1)*25,25 do
				local first=buffer.readu32(ast,p+1)
				if first>=request.position.line then break end
				local last=buffer.readu32(ast,p+13)
				if last~=0 and last<request.position.line then continue end
				local token=buffer.readu8(ast,p)
				if token~=7 and token~=1 then continue end
				local raw=GetText(document,first,buffer.readu32(ast,p+5),request.position.line,request.position.character)
				if not string.find(raw,"^%-%-%[=*%[#func[ \t]*<") and not string.find(raw,"^%-%-#func[ \t]*<") and not string.find(raw,"^%-%-%[=*%[#call[ \t]*<") and not string.find(raw,"^%-%-#call[ \t]*<") then return false end
				owner,shift=p,#raw-#before
				before=raw
				comment=1
				break
			end
		end
		if not comment then return false end
		local _,wordEnd,directive=string.find(before,"#([%a_]+)",comment)
		if directive~="header" and directive~="copy" and directive~="func" and directive~="call" and directive~="live" then return false end
		--#func<Inline>(ReadName;source=before;offset=(wordEnd or 0)+1;first=rootNameStart;last=rootNameEnd)
		local _,rootNameStart=string.find(before,"^[ \t]*<",(wordEnd or 0)+1)
		local rootNameEnd:number?=nil
		if rootNameStart then
		 local rootNameStartDepth=1
		 local rootNameStartCursor=rootNameStart+1
		 while true do
		  local rootNameStartMark=string.find(before,"[<>\r\n]",rootNameStartCursor)
		  if not rootNameStartMark then break end
		  local rootNameStartByte=string.byte(before,rootNameStartMark)
		  if rootNameStartByte==60 then rootNameStartDepth+=1
		  elseif rootNameStartByte==62 then
		   rootNameStartDepth-=1
		   if rootNameStartDepth==0 then rootNameEnd=rootNameStartMark;break end
		  else break end
		  rootNameStartCursor=rootNameStartMark+1
		 end
		end
		--\func
		if not rootNameEnd then return false end
		local binding:number?=nil
		local kind,prefix=1,2
		local search=rootNameEnd+1
		if directive=="func" or directive=="call" then
			local _,opening=string.find(before,"^[ \t]*%(",search)
			if opening then
				local ending=MacroArgumentEnd(before,opening,nil)
				if not ending then return false end
				search=ending+1
			end
		end
		while true do
			local first,last=string.find(before,"[&:]<",search)
			if not first then break end
			--#func<Inline>(ReadName;source=before;offset=last::number;first=bindingFirst;last=bindingLast)
			local _,bindingFirst=string.find(before,"^[ \t]*<",last::number)
			local bindingLast:number?=nil
			if bindingFirst then
			 local bindingFirstDepth=1
			 local bindingFirstCursor=bindingFirst+1
			 while true do
			  local bindingFirstMark=string.find(before,"[<>\r\n]",bindingFirstCursor)
			  if not bindingFirstMark then break end
			  local bindingFirstByte=string.byte(before,bindingFirstMark)
			  if bindingFirstByte==60 then bindingFirstDepth+=1
			  elseif bindingFirstByte==62 then
			   bindingFirstDepth-=1
			   if bindingFirstDepth==0 then bindingLast=bindingFirstMark;break end
			  else break end
			  bindingFirstCursor=bindingFirstMark+1
			 end
			end
			--\func
			if not bindingLast or bindingLast==#before and bindingLast==first+2 then
				if string.byte(before,first)==38 then binding=first;break end
				if string.byte(before,first-1)==58 then binding=first-1;kind=2;prefix=3;break end
			end
			search=(bindingLast or last::number)+1
		end
		if not binding or binding<=shift then return false end
		binding-=shift
		local marker=string.sub(before,comment)
		if kind==2 and (directive=="func" or directive=="call" or directive=="live" and rootNameEnd~=(rootNameStart::number)+1) then return true end
		for p=4,4+(buffer.readu32(ast,0)-1)*25,25 do
			if p==owner then continue end
			local first,last=buffer.readu32(ast,p+1),buffer.readu32(ast,p+13)
			if first>request.position.line then break end
			local open,close=buffer.readu32(ast,p+5),buffer.readu32(ast,p+21)
			if (first<request.position.line or open<request.position.character) and (last==0 or last>request.position.line or last==request.position.line and close>request.position.character) then
				local token=buffer.readu8(ast,p)
				if token<=4 and not (token==1 and first==request.position.line and open==comment and string.find(marker,"^%-%-%[=*%[#")) then return false end
				if token>=5 and (first<request.position.line or first==request.position.line and open~=comment and request.position.character>buffer.readu32(ast,p+9)) then return false end
			end
		end
		if not hasCodes then
			--#func<Inline>(GetCodes;document=document;ast=ast;definitions=definitions;codes=codes)
			if document and definitionsSeen[document]==definitions then
			 codes=localCodes[document]
			else
			 codes={ResolveDefinitions(definitions,ast,8),ResolveDefinitions(definitions,ast,9)}
			 if document and AST_[document] then
			  definitionsSeen[document]=definitions;localCodes[document]=codes
			  local providers=documentProviders[document]
			  if providers then
			   for section=1,2 do
			    local entries=providers[section]
			    local current=codes[section]
			    for key,entry in entries do
			     local saved--[[ProviderEntry]]=entry
			     if current[key]~=saved--[[Source]][1]::string then entries[key]=nil end
			    end
			   end
			  end
			 end
			end
			--\func
			hasCodes=true
		end
		local localNames=codes[kind]

		--#func<Inline>(ReadName;source=line;offset=(binding::number)+prefix-1;first=bindingFirst;last=closing)
		local _,bindingFirst=string.find(line,"^[ \t]*<",(binding::number)+prefix-1)
		local closing:number?=nil
		if bindingFirst then
		 local bindingFirstDepth=1
		 local bindingFirstCursor=bindingFirst+1
		 while true do
		  local bindingFirstMark=string.find(line,"[<>\r\n]",bindingFirstCursor)
		  if not bindingFirstMark then break end
		  local bindingFirstByte=string.byte(line,bindingFirstMark)
		  if bindingFirstByte==60 then bindingFirstDepth+=1
		  elseif bindingFirstByte==62 then
		   bindingFirstDepth-=1
		   if bindingFirstDepth==0 then closing=bindingFirstMark;break end
		  else break end
		  bindingFirstCursor=bindingFirstMark+1
		 end
		end
		--\func
		local ending=if closing then closing+1 else request.position.character
		local hasArguments=closing and string.find(line,"^[ \t]*%(",closing+1)
		local range={start={line=request.position.line,character=(binding::number)+prefix},["end"]={line=request.position.line,character=ending}}
		for scope=1,2 do
			for name,code in (if scope==1 then localNames else LibrarySources[kind+2]) do
				if scope==2 and localNames[name] then continue end
				table.insert(response.items,{label=name,kind=Enum.CompletionItemKind.Value,detail=if kind==1 then "AutoCompleter" else "Linter",documentation={value=(if scope==1 then "(local) " else "(global) ")..name},codeSample=code,textEdit={insert=range,replace=range,newText=name..">"..(if kind==1 and not hasArguments then "()" else "")}})
			end
		end
		table.insert(response.items,{label="Empty (none)",kind=Enum.CompletionItemKind.Value,textEdit={insert=range,replace=range,newText=">"}})
		return true
	end
	ProviderAnalysis=function(target:LuaSourceContainer,document:ScriptDocument?,ast:buffer,headers:Definitions,functions:Definitions,scopes:ScopeDefinitions,diagnostics:Diagnostics_Analysis_List):()
		if document and AST_[document] then
			--#func<Inline>(PruneScopes;document=document;scopes=scopes)
			if scopesSeen[document]~=scopes then
			 scopesSeen[document]=scopes
			 local starts=lineRecords[document]
			 if starts then
			  for ordinal,row in starts do
			   local indexed--[[LineEntry]]=row
			   if scopes[ordinal*16]~=indexed--[[Text]][1]::string then starts[ordinal]=nil end
			  end
			 end
			 local saved=lintRecords[document]
			 if saved then
			  for ordinal,row in saved do
			   local lint--[[LintEntry]]=row
			   if ordinal>0 and scopes[ordinal*16]~=lint--[[Text]][1]::string then saved[ordinal]=nil end
			  end
			 end
			end
			--\func
		end
		local codes:{{[string]:string}}
		local hasCodes=false
		local headerValues=(if document then ResolvedHeaders[document] else nil) or ResolveDefinitions(headers)
		local functionValues=(if document then ResolvedFunctions[document] else nil) or ResolveDefinitions(functions,ast,7)
		local synced=if document then SyncedMacroScopes[document] else nil
		local suppressMacros=synced==scopes or type(synced)=="string"
		local order=if document then macroOrders[document] else nil
		local count=0
		local replay=document~=nil and (scopes[0]==2 or order==nil or macroFunctionsSeen[document]~=functionValues)
		for i=1,if document then buffer.readu32(ast,0) else 0 do
			local slot=i*16
			if scopes[slot+4]~=1 or scopes[slot+8]=="" then continue end
			count+=1
			local name=scopes[slot+8]::string
			local code=functionValues[name] or Function_List_Code[name] or ""
			--#live<struct>&<struct>
			local cached--[[LintEntry]]=if document and lintRecords[document] then lintRecords[document][-count] else nil
			if not order or order[count]~=scopes[slot+5] or not cached or cached--[[Text]][1]::string~=scopes[slot] or cached--[[Code]][2]::string~=code or cached--[[Name]][3]::string~=name or cached--[[Owner]][4]::number~=(if functionValues[name]~=nil then 1 else 0) or cached--[[Revision]][5]::number~=revision or cached--[[Headers]][6]::StringMap~=headerValues then replay=true end
			--\live
		end
		if order and #order~=count then replay=true end
		local environment:MacroEnvironment={}
		local globalCalls=if replay and not suppressMacros then MacroNamespace(Function_List_Code,false,document,false,target) else nil
		local localCalls=if replay and not suppressMacros then MacroNamespace(functionValues,true,document,false,target) else nil
		local nextOrder=if replay then table.create(count)::{number} else nil
		local macroIndex=0
		for ordinal=1,buffer.readu32(ast,0) do
			local slot=ordinal*16
			local value=scopes[slot]
			if type(value)~="string" then continue end
			local p=4+(ordinal-1)*25
			local kind=buffer.readu8(ast,p)
			local text=value
			local linter=scopes[slot+3]
			local completer=scopes[slot+2]
			local run:ProviderRun?=nil
			local code=""
			for providerKind=1,2 do
				local name=if providerKind==1 then completer else linter
				if type(name)~="string" or name=="" then continue end
				if providerKind==1 and scopes[slot+11]==0 then
					--#func<Inline>(MissingBinding;ast=ast;ordinal=ordinal;scopes=scopes;kind=1;name=name;message="Unfinished completer argument list";severity=Enum.Severity.Error;diagnostics=diagnostics)
					local bindingP=4+(ordinal-1)*25
					local bindingDelta=scopes[ordinal*16+10+1*2]::number? or 0
					local bindingColumn=scopes[ordinal*16+11+1*2]::number? or 0
					local bindingCharacter=bindingColumn+(if bindingDelta==0 then buffer.readu32(ast,bindingP+5) else 0)
					local bindingLine=buffer.readu32(ast,bindingP+1)+bindingDelta
					table.insert(diagnostics,{range={start={line=bindingLine,character=bindingCharacter},["end"]={line=bindingLine,character=bindingCharacter+#name}},severity=Enum.Severity.Error,message="Unfinished completer argument list",code=if 1==1 then "AutoCompleter" else "Linter"})
					--\func
					continue
				end
				if not hasCodes then
					--#func<Inline>(GetCodes;document=document;ast=ast;definitions=functions;codes=codes)
					if document and definitionsSeen[document]==functions then
					 codes=localCodes[document]
					else
					 codes={ResolveDefinitions(functions,ast,8),ResolveDefinitions(functions,ast,9)}
					 if document and AST_[document] then
					  definitionsSeen[document]=functions;localCodes[document]=codes
					  local providers=documentProviders[document]
					  if providers then
					   for section=1,2 do
					    local entries=providers[section]
					    local current=codes[section]
					    for key,entry in entries do
					     local saved--[[ProviderEntry]]=entry
					     if current[key]~=saved--[[Source]][1]::string then entries[key]=nil end
					    end
					   end
					  end
					 end
					end
					--\func
					hasCodes=true
				end
				--#func<Inline>(GetProvider;run=provider;problem=problem;code=source;kind=providerKind;name=name;document=document;codes=codes)
				local provider:ProviderRun?=nil
				local problem:string?=nil
				local providerLocalSource=codes[providerKind][name]
				local providerSource=providerLocalSource or LibrarySources[providerKind+2][name]
				local source:string=providerSource or ""
				if not providerSource then
				 problem="Provider not found"
				else
				 local owner=if providerLocalSource and document and AST_[document] then document else nil
				 local cacheable=not providerLocalSource or owner~=nil
				 local providers=globalProviders[providerKind]
				 if owner then
				  local sets=documentProviders[owner]
				  if not sets then sets={{},{}};documentProviders[owner]=sets end
				  providers=sets[providerKind]
				 end
				 local providerHit--[[ProviderEntry]]=if cacheable then providers[name] else nil
				 if providerHit and providerHit--[[Source]][1]::string==source then
				  provider=providerHit--[[Run]][2]::ProviderRun?
				  problem=providerHit--[[Issue]][3]::string?
				 else
				  local providerModule=Instance.new("ModuleScript")
				  providerModule.Name=(if providerKind==1 then "Include auto completer: " else "Include linter: ")..name
				  providerModule.Archivable=false
				  providerModule.Parent=script
				  local success,result=pcall(UpdateSourceAsync,ScriptEditorService,providerModule,function():string
				   return if providerLocalSource then "--!optimize 2\n"..source else source
				  end)
				  if success then success,result=pcall(require,providerModule) end
				  Destroy(providerModule)
				  if not success then problem=(if type(result)=="string" then result::string elseif type(result)=="number" or type(result)=="boolean" or type(result)=="nil" then tostring(result) else "Non-string error ("..type(result)..")")
				  elseif type(result)~="function" then problem="Provider must return a function"
				  else provider=result::ProviderRun end
				  if cacheable and (not owner or AST_[owner]) then
				   local compiledProvider--[[ProviderEntry]]:ProviderRow={--[[Source]][1]=source,--[[Run]][2]=provider,--[[Issue]][3]=problem}
				   providers[name]=compiledProvider
				  end
				 end
				end
				--\func
				if not provider then
					--#func<Inline>(MissingBinding;ast=ast;ordinal=ordinal;scopes=scopes;kind=providerKind;name=name;message=(problem or "Provider not found");severity=(if codes[providerKind][name]==nil and LibrarySources[providerKind+2][name]==nil then Enum.Severity.Hint else Enum.Severity.Error);diagnostics=diagnostics)
					local bindingP=4+(ordinal-1)*25
					local bindingDelta=scopes[ordinal*16+10+providerKind*2]::number? or 0
					local bindingColumn=scopes[ordinal*16+11+providerKind*2]::number? or 0
					local bindingCharacter=bindingColumn+(if bindingDelta==0 then buffer.readu32(ast,bindingP+5) else 0)
					local bindingLine=buffer.readu32(ast,bindingP+1)+bindingDelta
					table.insert(diagnostics,{range={start={line=bindingLine,character=bindingCharacter},["end"]={line=bindingLine,character=bindingCharacter+#name}},severity=(if codes[providerKind][name]==nil and LibrarySources[providerKind+2][name]==nil then Enum.Severity.Hint else Enum.Severity.Error),message=(problem or "Provider not found"),code=if providerKind==1 then "AutoCompleter" else "Linter"})
					--\func
				end
				if providerKind==2 then run=provider;code=source end
			end
			local macro=(kind==7 or kind==11 or kind==12) and scopes[slot+4]==1 and scopes[slot+8]~=""
			if macro then
				macroIndex+=1
				if nextOrder then table.insert(nextOrder,scopes[slot+5]::number) end
			end
			local cacheIndex=if macro then -macroIndex else ordinal
			local name=if macro then scopes[slot+8] else linter
			if type(name)~="string" or name=="" or (not macro and (not run or (scopes[slot+1]::number)<0)) then
				continue
			end
			if macro then
				code=functionValues[name] or Function_List_Code[name] or ""
				if code=="" then continue end
			end
			local dependency=if macro then headerValues else EmptyValues
			local owner=if macro then (if functionValues[name]~=nil then 1 else 0) else (if codes and codes[2][name]~=nil then 3 else 2)
			local result:FlatLint?=nil
			--#live<struct>&<struct>
			local cached--[[LintEntry]]=if (not macro or not replay or suppressMacros) and document and lintRecords[document] then lintRecords[document][cacheIndex] else nil
			if cached and cached--[[Text]][1]::string==text and cached--[[Code]][2]::string==code and cached--[[Name]][3]::string==name and cached--[[Owner]][4]::number==owner and cached--[[Revision]][5]::number==revision and cached--[[Headers]][6]::StringMap==dependency then result=cached--[[Result]][7]::FlatLint end
			--\live
			if not result then
				--Sync already executed macros. Their generated text must not trigger another call.
				if macro and (not document or suppressMacros and synced~=scopes) then continue end
				local success:boolean
				local rows:unknown
				if macro and suppressMacros then success=true;rows=nil
				elseif macro then
					local output:unknown
					success,output,rows=pcall(RunMacro,name,if scopes[slot+5]==0 then nil else text,headerValues,functionValues,document,buffer.readu32(ast,p+1),ast,p,ordinal,macroIndex,false,target,environment,globalCalls,localCalls)
					if not success then rows=output end
				else success,rows=pcall(run::LinterRun,text) end
				if document and (AnalysisDirty[document] or not AST_[document]) then return end
				if success then
					local lintRows=rows::LintRows?
					--#func<Inline>(PackLint;rows=lintRows;name=name;result=cleanLint)
					local cleanLint:FlatLint=if lintRows then table.create(#lintRows*4)::FlatLint else {}
					if lintRows then
					 for i=1,#lintRows do
					  local row=lintRows[i]
					  local index=(i-1)*4
					  cleanLint[index+1]=row[1]
					  cleanLint[index+2]=row[2]
					  cleanLint[index+3]=row[3]
					  cleanLint[index+4]=(row[4]::string?) or "Diagnostic from <"..name..">"
					 end
					end
					--\func
					result=cleanLint
				else result={1,#text,Enum.Severity.Error,"<"..name..">: "..(if type(rows)=="string" then rows::string elseif type(rows)=="number" or type(rows)=="boolean" or type(rows)=="nil" then tostring(rows) else "Non-string error ("..type(rows)..")")} end
				if document and AST_[document] then
					--#func<Inline>(StoreLint;document=document;ordinal=cacheIndex;text=text;code=code;name=name;dependency=dependency;owner=owner;result=(result::FlatLint))
					local savedLint=lintRecords[document]
					if not savedLint then savedLint={};lintRecords[document]=savedLint end
					local stored--[[LintEntry]]:LintRecord={--[[Text]][1]=text,--[[Code]][2]=code,--[[Name]][3]=name,--[[Owner]][4]=owner,--[[Revision]][5]=revision,--[[Headers]][6]=dependency,--[[Result]][7]=(result::FlatLint)}
					savedLint[cacheIndex]=stored
					--\func
				end
			end
			--#func<Inline>(BasePosition;line=baseLine;character=baseCharacter;ast=ast;ordinal=ordinal;scopes=scopes)
			local baseLineToken=4+(ordinal-1)*25
			local baseLineDelta=scopes[ordinal*16+6]::number
			local baseLine=buffer.readu32(ast,baseLineToken+1)+baseLineDelta
			local baseCharacter=(scopes[ordinal*16+7]::number)+(if baseLineDelta==0 then buffer.readu32(ast,baseLineToken+5) else 0)
			--\func
			--#func<Inline>(LinesFor;document=document;ordinal=ordinal;text=text;lines=lintLines)
			local lintLines:{number}
			local indexedLines=if document then lineRecords[document] else nil
			local lineHit--[[LineEntry]]=if indexedLines then indexedLines[ordinal] else nil
			if lineHit and lineHit--[[Text]][1]::string==text then
			 lintLines=lineHit--[[Starts]][2]::{number}
			else
			 lintLines={1}
			 local nextLine=string.find(text,"\n",1,true)
			 while nextLine do table.insert(lintLines,nextLine+1);nextLine=string.find(text,"\n",nextLine+1,true) end
			 if document and AST_[document] then
			  if not indexedLines then indexedLines={};lineRecords[document]=indexedLines end
			  local freshLines--[[LineEntry]]:LineRecord={--[[Text]][1]=text,--[[Starts]][2]=lintLines}
			  (indexedLines::{[number]:LineRecord})[ordinal]=freshLines
			 end
			end
			--\func
			--#func<Inline>(AppendLint;result=(result::FlatLint);lines=lintLines;baseLine=baseLine;baseCharacter=baseCharacter;diagnostics=diagnostics;name=name)
			for index=1,#(result::FlatLint),4 do
			 local firstLineLower,firstLineUpper=1,#lintLines
			 while firstLineLower<firstLineUpper do
			  local middle=(firstLineLower+firstLineUpper+1)//2
			  if lintLines[middle]<=((result::FlatLint)[index]::number) then firstLineLower=middle else firstLineUpper=middle-1 end
			 end
			 local firstLine=baseLine+firstLineLower-1
			 local firstCharacter=((result::FlatLint)[index]::number)-lintLines[firstLineLower]+1+(if firstLineLower==1 then baseCharacter-1 else 0)
			 local lastLineLower,lastLineUpper=1,#lintLines
			 while lastLineLower<lastLineUpper do
			  local middle=(lastLineLower+lastLineUpper+1)//2
			  if lintLines[middle]<=(((result::FlatLint)[index+1]::number)+1) then lastLineLower=middle else lastLineUpper=middle-1 end
			 end
			 local lastLine=baseLine+lastLineLower-1
			 local lastCharacter=(((result::FlatLint)[index+1]::number)+1)-lintLines[lastLineLower]+1+(if lastLineLower==1 then baseCharacter-1 else 0)
			 table.insert(diagnostics,{range={start={line=firstLine,character=firstCharacter},["end"]={line=lastLine,character=lastCharacter}},severity=(result::FlatLint)[index+2]::Enum.Severity,message=(result::FlatLint)[index+3]::string,code=name})
			end
			--\func
		end
		if document and AST_[document] and not AnalysisDirty[document] and nextOrder then
			local rowsByIndex=lintRecords[document]
			if order and rowsByIndex then for i=macroIndex+1,#order do rowsByIndex[-i]=nil end end
			if scopes[0]==2 then scopes[0]=1 end
			macroOrders[document]=nextOrder;macroFunctionsSeen[document]=functionValues
		end
	end
	--Public automation functions; library tables remain private.
	do
		local erasePrompt:ImageButton?=nil
		ExportLibrary=function(binary:boolean,selectEditor:boolean,level:number?,showEditor:boolean?,picks:LibraryPick?,settings:number?):string
			local data:string
			if picks then
				local mask=settings or 0
				local entries={}::{{LibraryEntry}}
				for kind=1,4 do
					local list={}::{LibraryEntry}
					for name in picks[kind] do
						local source=LibrarySources[kind][name]
						if source~=nil then table.insert(list,{Title=name,Code=source}) end
					end
					if #list>0 then mask+=bit32.lshift(32,kind) end
					entries[kind]=list
				end
				if mask==0 then error("Empty selection",0) end
				local selected:JSON_Export={
					Partial=true,
					Path=if bit32.btest(mask,32) then Path_String else nil,
					Analysis=if bit32.btest(mask,4) then ScriptAnalisis_bool else nil,
					AutoSave=if bit32.btest(mask,2) then AutoSave else nil,
					VolumeEnabled=if bit32.btest(mask,8) then VolumeEnabled else nil,
					SoundVolumeMult=if bit32.btest(mask,16) then SoundVolumeMult else nil,
					SaveDelay=if bit32.btest(mask,1) then SaveDelay else nil,
					Headers=if #entries[1]>0 then entries[1] else nil,
					Functions=if #entries[2]>0 then entries[2] else nil,
					AutoCompleters=if #entries[3]>0 then entries[3] else nil,
					Linters=if #entries[4]>0 then entries[4] else nil
				}
				data=if binary then EncodeTransfer(selected,mask,level) else JSONEncode(HttpService,selected)
			elseif binary then data=buffer.tostring(Base64Encode(EncodingService,CompressBuffer(EncodingService,SerializeLibrary(),Enum.CompressionAlgorithm.Zstd,level or 22)))
			else
				local sections={}::{{LibraryEntry}}
				for kind=1,4 do
					local entries=table.create(LibraryCount[kind])::{LibraryEntry}
					for name,code in LibrarySources[kind] do table.insert(entries,{Title=name,Code=code}) end
					sections[kind]=entries
				end
				data=JSONEncode(HttpService,{Path=Path_String,Analysis=ScriptAnalisis_bool,AutoSave=AutoSave,VolumeEnabled=VolumeEnabled,SoundVolumeMult=SoundVolumeMult,SaveDelay=SaveDelay,Headers=sections[1],Functions=sections[2],AutoCompleters=sections[3],Linters=sections[4]}::JSON_Export)
			end
			if not selectEditor and not showEditor then return data end
			for _=1,2 do
				local existing=ExportScript
				local target:LuaSourceContainer
				if existing and existing.Parent then target=existing
				else
					local editor=Instance.new("Script")
					editor.Name="Include: Export Data"
					editor.Archivable=false
					editor.RunContext=Enum.RunContext.Plugin
					editor.Enabled=false
					Once(editor.Destroying,function():() if ExportScript==editor then ExportScript=nil end end)
					ExportScript=editor
					editor.Parent=game
					target=editor
				end
				local success,reason=pcall(UpdateSourceAsync,ScriptEditorService,target,function():string return data end)
				if not Main.Parent then return data end
				if target.Parent then
					if not success then warn("[Include] Could not write the export Script: "..tostring(reason),script);return data end
					local called,opened,openError=pcall(OpenScriptDocumentAsync,ScriptEditorService,target,nil)
					if not Main.Parent then return data end
					if target.Parent then
						if selectEditor then Set_Selection(Selection,{target}) end
						if not called or not opened then
							warn("[Include] Could not open the export Script: "..tostring(if called then openError else opened),target)
						end
						return data
					end
				end
			end
			warn("[Include] The export Script was removed during export.",script)
			return data
		end

		--#header<RegisterLibrary>
--[====[if #name==0 or #name>255 or not utf8.len(name) or (string.find(name,"[\r\n]") or string.find(name,"[<>]") and not string.find("<"..name..">","^%b<>$")) then error("[Include] Invalid library name",2) end
if not utf8.len(source) then error("[Include] Source must be UTF8",2) end
local existing=LibraryLower[@section@][string.lower(name)]
if existing then
 local editor=LibraryEditors[@section@][existing]
 if editor then UpdateSourceAsync(ScriptEditorService,editor,function():string return source end) end
 LibrarySources[@section@][existing]=source
 if @section@==2 then MacroCache[existing]=nil end
 local notify=LibraryChanged;if notify then notify() end
else RegisterHeader(name,source,@section@) end
RefreshLibrary()
return existing or name]====]
		--#header<GetLibrary>
--[====[local existing=LibraryLower[@section@][string.lower(name)]
return if existing then LibrarySources[@section@][existing] else nil]====]
		--#header<ListLibrary>
--[====[local names=table.create(LibraryCount[@section@])::{string}
for name in LibrarySources[@section@] do table.insert(names,name) end
table.sort(names)
return names]====]
		--#header<DeleteLibrary>
--[====[local folded=string.lower(name)
local existing=LibraryLower[@section@][folded]
if not existing then return false end
local row=LibraryRows[@section@][existing]
if SelectedHeader==row then SelectedHeader=nil;SelectedHeader_string=nil end
BrightText_Header_Labels[row]=nil
LibraryRows[@section@][existing]=nil;LibrarySources[@section@][existing]=nil;LibraryLower[@section@][folded]=nil
LibraryCount[@section@]-=1
Destroy(row)
local editor=LibraryEditors[@section@][existing]
if editor then LibraryViews[editor]=nil;LibraryEditors[@section@][existing]=nil;Destroy(editor) end
if @section@==2 then MacroCache[existing]=nil end
local notify=LibraryChanged;if notify then notify() end
RefreshLibrary()
return true]====]
		local api=table.freeze({
			RegisterHeader=function(name:string,source:string):string
				--#func<Inline>(RegisterLibrary;section=1)
				if #name==0 or #name>255 or not utf8.len(name) or (string.find(name,"[\r\n]") or string.find(name,"[<>]") and not string.find("<"..name..">","^%b<>$")) then error("[Include] Invalid library name",2) end
				if not utf8.len(source) then error("[Include] Source must be UTF8",2) end
				local existing=LibraryLower[1][string.lower(name)]
				if existing then
				 local editor=LibraryEditors[1][existing]
				 if editor then UpdateSourceAsync(ScriptEditorService,editor,function():string return source end) end
				 LibrarySources[1][existing]=source
				 if 1==2 then MacroCache[existing]=nil end
				 local notify=LibraryChanged;if notify then notify() end
				else RegisterHeader(name,source,1) end
				RefreshLibrary()
				return existing or name
				--\func
			end,
			GetHeader=function(name:string):string?
				--#func<Inline>(GetLibrary;section=1)
				local existing=LibraryLower[1][string.lower(name)]
				return if existing then LibrarySources[1][existing] else nil
				--\func
			end,
			ListHeaders=function():{string}
				--#func<Inline>(ListLibrary;section=1)
				local names=table.create(LibraryCount[1])::{string}
				for name in LibrarySources[1] do table.insert(names,name) end
				table.sort(names)
				return names
				--\func
			end,
			DeleteHeader=function(name:string):boolean
				--#func<Inline>(DeleteLibrary;section=1)
				local folded=string.lower(name)
				local existing=LibraryLower[1][folded]
				if not existing then return false end
				local row=LibraryRows[1][existing]
				if SelectedHeader==row then SelectedHeader=nil;SelectedHeader_string=nil end
				BrightText_Header_Labels[row]=nil
				LibraryRows[1][existing]=nil;LibrarySources[1][existing]=nil;LibraryLower[1][folded]=nil
				LibraryCount[1]-=1
				Destroy(row)
				local editor=LibraryEditors[1][existing]
				if editor then LibraryViews[editor]=nil;LibraryEditors[1][existing]=nil;Destroy(editor) end
				if 1==2 then MacroCache[existing]=nil end
				local notify=LibraryChanged;if notify then notify() end
				RefreshLibrary()
				return true
				--\func
			end,
			RegisterMacroFunction=function(name:string,source:string):string
				--#func<Inline>(RegisterLibrary;section=2)
				if #name==0 or #name>255 or not utf8.len(name) or (string.find(name,"[\r\n]") or string.find(name,"[<>]") and not string.find("<"..name..">","^%b<>$")) then error("[Include] Invalid library name",2) end
				if not utf8.len(source) then error("[Include] Source must be UTF8",2) end
				local existing=LibraryLower[2][string.lower(name)]
				if existing then
				 local editor=LibraryEditors[2][existing]
				 if editor then UpdateSourceAsync(ScriptEditorService,editor,function():string return source end) end
				 LibrarySources[2][existing]=source
				 if 2==2 then MacroCache[existing]=nil end
				 local notify=LibraryChanged;if notify then notify() end
				else RegisterHeader(name,source,2) end
				RefreshLibrary()
				return existing or name
				--\func
			end,
			GetMacroFunction=function(name:string):string?
				--#func<Inline>(GetLibrary;section=2)
				local existing=LibraryLower[2][string.lower(name)]
				return if existing then LibrarySources[2][existing] else nil
				--\func
			end,
			ListMacroFunctions=function():{string}
				--#func<Inline>(ListLibrary;section=2)
				local names=table.create(LibraryCount[2])::{string}
				for name in LibrarySources[2] do table.insert(names,name) end
				table.sort(names)
				return names
				--\func
			end,
			DeleteMacroFunction=function(name:string):boolean
				--#func<Inline>(DeleteLibrary;section=2)
				local folded=string.lower(name)
				local existing=LibraryLower[2][folded]
				if not existing then return false end
				local row=LibraryRows[2][existing]
				if SelectedHeader==row then SelectedHeader=nil;SelectedHeader_string=nil end
				BrightText_Header_Labels[row]=nil
				LibraryRows[2][existing]=nil;LibrarySources[2][existing]=nil;LibraryLower[2][folded]=nil
				LibraryCount[2]-=1
				Destroy(row)
				local editor=LibraryEditors[2][existing]
				if editor then LibraryViews[editor]=nil;LibraryEditors[2][existing]=nil;Destroy(editor) end
				if 2==2 then MacroCache[existing]=nil end
				local notify=LibraryChanged;if notify then notify() end
				RefreshLibrary()
				return true
				--\func
			end,
			RegisterAutoCompleter=function(name:string,source:string):string
				--#func<Inline>(RegisterLibrary;section=3)
				if #name==0 or #name>255 or not utf8.len(name) or (string.find(name,"[\r\n]") or string.find(name,"[<>]") and not string.find("<"..name..">","^%b<>$")) then error("[Include] Invalid library name",2) end
				if not utf8.len(source) then error("[Include] Source must be UTF8",2) end
				local existing=LibraryLower[3][string.lower(name)]
				if existing then
				 local editor=LibraryEditors[3][existing]
				 if editor then UpdateSourceAsync(ScriptEditorService,editor,function():string return source end) end
				 LibrarySources[3][existing]=source
				 if 3==2 then MacroCache[existing]=nil end
				 local notify=LibraryChanged;if notify then notify() end
				else RegisterHeader(name,source,3) end
				RefreshLibrary()
				return existing or name
				--\func
			end,
			GetAutoCompleter=function(name:string):string?
				--#func<Inline>(GetLibrary;section=3)
				local existing=LibraryLower[3][string.lower(name)]
				return if existing then LibrarySources[3][existing] else nil
				--\func
			end,
			ListAutoCompleters=function():{string}
				--#func<Inline>(ListLibrary;section=3)
				local names=table.create(LibraryCount[3])::{string}
				for name in LibrarySources[3] do table.insert(names,name) end
				table.sort(names)
				return names
				--\func
			end,
			DeleteAutoCompleter=function(name:string):boolean
				--#func<Inline>(DeleteLibrary;section=3)
				local folded=string.lower(name)
				local existing=LibraryLower[3][folded]
				if not existing then return false end
				local row=LibraryRows[3][existing]
				if SelectedHeader==row then SelectedHeader=nil;SelectedHeader_string=nil end
				BrightText_Header_Labels[row]=nil
				LibraryRows[3][existing]=nil;LibrarySources[3][existing]=nil;LibraryLower[3][folded]=nil
				LibraryCount[3]-=1
				Destroy(row)
				local editor=LibraryEditors[3][existing]
				if editor then LibraryViews[editor]=nil;LibraryEditors[3][existing]=nil;Destroy(editor) end
				if 3==2 then MacroCache[existing]=nil end
				local notify=LibraryChanged;if notify then notify() end
				RefreshLibrary()
				return true
				--\func
			end,
			RegisterLinter=function(name:string,source:string):string
				--#func<Inline>(RegisterLibrary;section=4)
				if #name==0 or #name>255 or not utf8.len(name) or (string.find(name,"[\r\n]") or string.find(name,"[<>]") and not string.find("<"..name..">","^%b<>$")) then error("[Include] Invalid library name",2) end
				if not utf8.len(source) then error("[Include] Source must be UTF8",2) end
				local existing=LibraryLower[4][string.lower(name)]
				if existing then
				 local editor=LibraryEditors[4][existing]
				 if editor then UpdateSourceAsync(ScriptEditorService,editor,function():string return source end) end
				 LibrarySources[4][existing]=source
				 if 4==2 then MacroCache[existing]=nil end
				 local notify=LibraryChanged;if notify then notify() end
				else RegisterHeader(name,source,4) end
				RefreshLibrary()
				return existing or name
				--\func
			end,
			GetLinter=function(name:string):string?
				--#func<Inline>(GetLibrary;section=4)
				local existing=LibraryLower[4][string.lower(name)]
				return if existing then LibrarySources[4][existing] else nil
				--\func
			end,
			ListLinters=function():{string}
				--#func<Inline>(ListLibrary;section=4)
				local names=table.create(LibraryCount[4])::{string}
				for name in LibrarySources[4] do table.insert(names,name) end
				table.sort(names)
				return names
				--\func
			end,
			DeleteLinter=function(name:string):boolean
				--#func<Inline>(DeleteLibrary;section=4)
				local folded=string.lower(name)
				local existing=LibraryLower[4][folded]
				if not existing then return false end
				local row=LibraryRows[4][existing]
				if SelectedHeader==row then SelectedHeader=nil;SelectedHeader_string=nil end
				BrightText_Header_Labels[row]=nil
				LibraryRows[4][existing]=nil;LibrarySources[4][existing]=nil;LibraryLower[4][folded]=nil
				LibraryCount[4]-=1
				Destroy(row)
				local editor=LibraryEditors[4][existing]
				if editor then LibraryViews[editor]=nil;LibraryEditors[4][existing]=nil;Destroy(editor) end
				if 4==2 then MacroCache[existing]=nil end
				local notify=LibraryChanged;if notify then notify() end
				RefreshLibrary()
				return true
				--\func
			end,
			Load=function(value:string|LuaSourceContainer,merge:boolean?,skipConflicts:boolean?):boolean
				return ImportLibrary(if type(value)=="string" then value else GetEditorSource(ScriptEditorService,value),merge==true,skipConflicts==true)
			end,
			yshd_to_json=YSHDToJSON,
			json_to_yshd=function(data:string):string local dataTable,mask=ParseJSONLibrary(data);return EncodeTransfer(dataTable,mask,nil) end,
			ExportBinary=function(selectEditor:boolean?):string return ExportLibrary(true,selectEditor==true) end,
			ExportJSON=function(selectEditor:boolean?):string return ExportLibrary(false,selectEditor==true) end,
			PromptEraseData=function():()
				if erasePrompt then return end
				Widget.Enabled=true
				local window,bar=CreateWindow("Reset Include data")
				erasePrompt=bar
				Once(bar.Destroying,function():() erasePrompt=nil end)
				local confirm=CreateWarningWindow(window,"Reset all libraries and settings?","rbxassetid://101266206703626")
				confirm.Text="Reset"
				Once(confirm.MouseButton1Click,function():()
					confirm.Active=false
					LibraryMode=0;SearchBar_Text="";SearchBar.Text=""
					if ExportScript then Destroy(ExportScript);ExportScript=nil end
					ImportLibrary(DefaultYSHD,false,false)
					--#include<SaveData>
					if CanSaveSettings then
					 local buff=Base64Encode(EncodingService,CompressBuffer(EncodingService,SerializeLibrary(),Enum.CompressionAlgorithm.Zstd))
					 SetSetting(plugin,"Include_Plugin_YS",buffer.tostring(buff))
					end
					--\include
					Destroy(bar)
				end)
			end,
			Update=function(target:LuaSourceContainer):boolean
				return UpdateAsyncCode(FindScriptDocument(ScriptEditorService,target),target)
			end,
			UpdateAll=function():(number,number)
				local updated,failed=0,0
				for _,target in GetDescendants(game) do
					if not IsA(target,"LuaSourceContainer") or ImportEditors[target::LuaSourceContainer] then continue end
					local source=target::LuaSourceContainer
					local success,result=pcall(UpdateAsyncCode,FindScriptDocument(ScriptEditorService,source),source)
					if success and result then updated+=1
					else
						failed+=1
						if not success then warn("[Include] "..tostring(result),source) end
					end
				end
				return updated,failed
			end,
			UpdatePath=FuncSyncScriptHeaders,
			SetPath=function(value:string):boolean
				if #value>255 or not utf8.len(value) or not pcall(ParsePath_func,value) then return false end
				Path_String=value
				path.Text=value
				IsValidPath=true
				path.TextColor3=BrightText
				return true
			end,
			Save=function():()
				if not CanSaveSettings then warn("[Include] Saved library retained. Use a Replace import or confirm reset before saving.",script);return end
				--#include<SaveData>
				if CanSaveSettings then
				 local buff=Base64Encode(EncodingService,CompressBuffer(EncodingService,SerializeLibrary(),Enum.CompressionAlgorithm.Zstd))
				 SetSetting(plugin,"Include_Plugin_YS",buffer.tostring(buff))
				end
				--\include
			end,
		})
		_G.Include=api
		local previousUnload=Unload
		Unload=function():()
			if _G.Include==api then _G.Include=nil end
			previousUnload()
		end
	end

end)()

Once(Plugin_Unloading,Unload)

Main.Parent=Widget

--Notify dependants only after the API, UI and unload handler are ready.
local waiting=_G.IncludeWait
if type(waiting)=="table" then
	for _,callback in waiting do
		if type(callback)=="function" or (type(callback)=="thread" and coroutine.status(callback)=="suspended") then task.spawn(callback) end
	end
end