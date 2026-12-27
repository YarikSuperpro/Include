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
type JSON_Export={Path:string,Analysis:boolean,AutoSave:boolean,VolumeEnabled:boolean,SoundVolumeMult:number,SaveDelay:number,Headers:{LibraryEntry},Functions:{LibraryEntry},AutoCompleters:{LibraryEntry},Linters:{LibraryEntry}}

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

--#header<ValidateJSONLibrary>
--[====[if type(decoded)~="table" then error("Invalid library settings",0) end
local path=decoded.Path
if type(path)~="string" or #path>255 or not utf8.len(path) then error("Invalid export path",0) end
if type(decoded.SaveDelay)~="number" or decoded.SaveDelay<1 or decoded.SaveDelay>256 or decoded.SaveDelay%1~=0 then error("SaveDelay must be 1..256",0) end
if type(decoded.SoundVolumeMult)~="number" or not (decoded.SoundVolumeMult>=0 and decoded.SoundVolumeMult<=1) then error("Invalid volume",0) end
if type(decoded.AutoSave)~="boolean" or type(decoded.Analysis)~="boolean" or type(decoded.VolumeEnabled)~="boolean" or type(decoded.Headers)~="table" then error("Invalid library settings",0) end
if type(decoded.Functions)~="table" or type(decoded.AutoCompleters)~="table" or type(decoded.Linters)~="table" then error("Invalid provider/function list",0) end
for section=1,4 do
 local entries=if section==1 then decoded.Headers elseif section==2 then decoded.Functions elseif section==3 then decoded.AutoCompleters else decoded.Linters
 for _,entry in entries do
  if type(entry)~="table" or type(entry.Title)~="string" or #entry.Title==0 or #entry.Title>255 or not utf8.len(entry.Title) or string.find(entry.Title,"[\r\n]") or string.find(entry.Title,"[<>]") and not string.find("<"..entry.Title..">","^%b<>$") or type(entry.Code)~="string" or not utf8.len(entry.Code) then error("Invalid library entry",0) end
 end
end]====]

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

local ReadBinaryLibrary = function(data:string|buffer):(buffer,number,number,number,string)
	local buff=if type(data)=="string" then DecompressBuffer(EncodingService,Base64Decode(EncodingService,buffer.fromstring(data)),Enum.CompressionAlgorithm.Zstd) else data
	if buffer.readu32(buff,0)~=0x44485359 then error("Invalid YSHD signature",0) end
	local delay,flags,volume,syncPath=0,0,0,""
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
		if opcode==1 then delay=buffer.readu8(buff,ptr)+1
		elseif opcode==2 then flags=buffer.readu8(buff,ptr)
		elseif opcode==3 then volume=buffer.readu8(buff,ptr)/255
		elseif opcode==0x81 then syncPath=buffer.readstring(buff,ptr,size)
		elseif opcode>=0xC1 and opcode<=0xC4 then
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
	if delay==0 then error("Missing YSHD save delay",0) end
	if not utf8.len(syncPath) then error("Invalid export path",0) end
	return buff,delay,flags,volume,syncPath
end

--#header<IncludeAPISource>
--[====[local __Include:{RegisterHeader:(name:string,source:string)->();RegisterMacroFunction:(name:string,source:string)->();RegisterAutoCompleter:(name:string,source:string)->();RegisterLinter:(name:string,source:string)->();GetHeader:(name:string)->string?;GetMacroFunction:(name:string)->string?;GetAutoCompleter:(name:string)->string?;GetLinter:(name:string)->string?;ListHeaders:()->{string};ListMacroFunctions:()->{string};ListAutoCompleters:()->{string};ListLinters:()->{string};DeleteHeader:(name:string)->boolean;DeleteMacroFunction:(name:string)->boolean;DeleteAutoCompleter:(name:string)->boolean;DeleteLinter:(name:string)->boolean;Update:(script:LuaSourceContainer)->boolean;UpdateAll:()->(number,number);UpdatePath:()->(number,number);SetPath:(path:string)->boolean;Load:((data:string|LuaSourceContainer)->boolean)&((data:string|LuaSourceContainer,merge:boolean,skipConflicts:boolean?)->boolean);ExportBinary:(selectEditor:boolean?)->string;ExportJSON:(selectEditor:boolean?)->string;Save:()->();PromptEraseData:()->()}=_G.Include;if not __Include then local T:{thread}=_G.IncludeWait;if not T then T={};_G.IncludeWait=T end;table.insert(T,coroutine.running());coroutine.yield();__Include=_G.Include::typeof(__Include) end]====]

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

local DefaultYSHD=--[[#func<BuildDefaultYSHD>()]]buffer.fromstring("YSHD\001\014\002\007\003\255\129\000\193!\000\000\000\004Test--[[Hello im a test header]]\193\216\004\000\000\010IncludeAPIlocal __Include:{RegisterHeader:(name:string,source:string)->();RegisterMacroFunction:(name:string,source:string)->();RegisterAutoCompleter:(name:string,source:string)->();RegisterLinter:(name:string,source:string)->();GetHeader:(name:string)->string?;GetMacroFunction:(name:string)->string?;GetAutoCompleter:(name:string)->string?;GetLinter:(name:string)->string?;ListHeaders:()->{string};ListMacroFunctions:()->{string};ListAutoCompleters:()->{string};ListLinters:()->{string};DeleteHeader:(name:string)->boolean;DeleteMacroFunction:(name:string)->boolean;DeleteAutoCompleter:(name:string)->boolean;DeleteLinter:(name:string)->boolean;Update:(script:LuaSourceContainer)->boolean;UpdateAll:()->(number,number);UpdatePath:()->(number,number);SetPath:(path:string)->boolean;Load:((data:string|LuaSourceContainer)->boolean)&((data:string|LuaSourceContainer,merge:boolean,skipConflicts:boolean?)->boolean);ExportBinary:(selectEditor:boolean?)->string;ExportJSON:(selectEditor:boolean?)->string;Save:()->();PromptEraseData:()->()}=_G.Include;if not __Include then local T:{thread}=_G.IncludeWait;if not T then T={};_G.IncludeWait=T end;table.insert(T,coroutine.running());coroutine.yield();__Include=_G.Include::typeof(__Include) end")--[[\func]]

local Action_SyncHeaders = CreatePluginAction(plugin,"Include_YS_SyncHeaders","Sync Headers","Sync button keybind.","rbxassetid://93518966918582",true)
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
	path.PlaceholderText="workspace or ServerScriptService"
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
	ImageButton_Hover(Export,"Export headers and functions")
end
local Import = Instance.new("ImageButton") do
	Import.BackgroundTransparency=1
	Import.Image="rbxassetid://121989097272758"
	Import.Position=UDim2.new(1,-200,0,0)
	Import.Size=UDim2_50
	Import.Parent=ActionBarBG
	ImageButton_Hover(Import,"Import headers and functions")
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
type MacroRun=(string?,{[string]:string},{[string]:string},{[string]:MacroRun},{[string]:MacroRun},MacroEnvironment,boolean,buffer,number)->(string?,LintRows?)
type MacroFunctions={[string]:MacroRun}
local MacroCache = {}::{[string]:MacroRun}
local MacroSources = {}::{[string]:string}
local DocumentMacros = {}::{[ScriptDocument]:{[string]:MacroRun}}
local DocumentMacroSources = {}::{[ScriptDocument]:{[string]:string}}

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
--#def_func<LibraryTab>(value:string,headers:{[string]:string},local_headers:{[string]:string},global_functions,local_functions,env,returns,ast,index)
--[====[
local button,label,offset,width,mode=string.match(value,"^(%a%w*) (%a%w*) (%d+) (%d+) ?(%d*)$")
if not button then error("Expected button label offset width [mode]") end
local inline=local_functions.Inline
local code=inline("LibraryTabButton;button="..button..";label="..string.format("%q",label)..";offset="..offset..";width="..width,headers,local_headers,global_functions,local_functions,env,returns,ast,index)
if mode~="" then
 code..="\n"..inline("LibraryTabClick;button="..button..";mode="..mode,headers,local_headers,global_functions,local_functions,env,returns,ast,index)
end
return code
]====]
--#def_func<LibraryTabColors>(value:string,headers:{[string]:string},local_headers:{[string]:string},global_functions,local_functions,env,returns,ast,index)
--[====[
local inline=local_functions.Inline
local output={}
for button in string.gmatch(value,"%a%w*") do
 output[#output+1]=inline("LibraryTabColor;button="..button,headers,local_headers,global_functions,local_functions,env,returns,ast,index)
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

--#def_func<Greet>(value, headers, local_headers, global_functions, local_functions, env, returns, ast, index)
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
Macros receive value, global headers, local headers, global functions, local functions, env, returns, ast, index.
Function namespaces contain callables; pass all nine arguments when composing them.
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
if not LibraryLower[1]["includeapi"] then RegisterHeader("IncludeAPI",--[[#func<BuildDefaultYSHD>(api)]]buffer.readstring(DefaultYSHD,66,1229)--[[\func]]) end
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
		RegisterHeader(text,if creatingKind==1 then "" elseif creatingKind==2 then "--!strict\n--!optimize 2\ntype Lint={number|Enum.Severity|string}\ntype Macro=(string?,{[string]:string},{[string]:string},{[string]:Macro},{[string]:Macro},{[string]:unknown},boolean,buffer,number)->(string?,{Lint}?)\nreturn function(value:string?,headers:{[string]:string},local_headers:{[string]:string},global_functions:{[string]:Macro},local_functions:{[string]:Macro},env:{[string]:unknown},returns:boolean,ast:buffer,index:number):(string?,{Lint}?)\n\treturn \"Lol \"..(value or \"\"),nil\nend" elseif creatingKind==3 then "--!strict\n--!optimize 2\ntype Completion={number|string}\ntype Completer=(string?,string,number,{[string]:Completer},{[string]:Completer})->{Completion}?\nreturn function(value:string?,written:string,position:number,global_completers:{[string]:Completer},local_completers:{[string]:Completer}):{Completion}?\n\tlocal word=string.match(string.sub(written,1,position-1),\"[%w_]*$\") or \"\"\n\treturn {{position-#word,position-1,value or \"Example\"}}\nend" else "--!strict\n--!optimize 2\ntype Lint={number|Enum.Severity|string}\nreturn function(text:string):{Lint}?\n\treturn nil\nend",creatingKind)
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
			MacroSources[Name]=nil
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


local UDim2_fromScale0__25_0__5 = UDim2.fromScale(0.25,0.5)
local UDim2_fromScale0__75_0__5 = UDim2.fromScale(0.75,0.5)
local UDim2_fromScale0__1_0__344 = UDim2.fromScale(0.1,0.344)
local UDim2_fromScale0__25_0__966 = UDim2.fromScale(0.25,0.966)
local UDim2_fromScale0__1_0__966 = UDim2.fromScale(0.1,0.966)
local UDim2_new1_i10_0__966_0 = UDim2.new(1,-10,0.966,0)
local UDim2_new_1_i66_0__966_0 = UDim2.new(1,-66,0.966,0)
local UDim2_fromScale_0_19__0_344 = UDim2.fromScale(0.19,0.344)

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
local ExportLibrary:(boolean,boolean,number?,boolean?)->string
Connect(Export.MouseButton1Click,function():()
	PlaySound("rbxassetid://103866342467024",2)

	local Font_ = Font_
	local IsBinaryFormat = true
	local SelectExport = false
	local CompressionLvl = 22

	local Window,Bar = CreateWindow("Include: Export Data")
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
		Ok.Parent=Window
	end
	--[Children] {
	local temp = Instance.new("UIGradient") do
		temp.Color=Window_Gradient
		temp.Rotation=-90
		temp.Parent=Ok
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_2
		temp.Transparency=0.9
		temp.ZIndex=9
		temp.Parent=Ok
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_1
		temp.Transparency=0.75
		temp.ZIndex=9
		temp.Parent=Ok
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.Transparency=0.5
		temp.ZIndex=9
		temp.Parent=Ok
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_3
		temp.Transparency=0.95
		temp.ZIndex=9
		temp.Parent=Ok
	end
	local UDim2_fromScale_0_19__0_344 = UDim2_fromScale_0_19__0_344
	--Save_Label
	temp = Instance.new("TextLabel"); do
		temp.AnchorPoint=Vector2.one
		temp.BackgroundTransparency=1
		temp.FontFace=Font_
		temp.Position=UDim2_new_1_i66_0__966_0
		temp.Size=UDim2_fromScale_0_19__0_344
		temp.Text="Select"
		temp.TextColor3=Color3_Black
		temp.TextSize=40
		temp.TextTruncate=Enum.TextTruncate.SplitWord
		temp.ZIndex=10
		temp.Parent=Window
	end

	local Save_Button = Instance.new("ImageButton") do
		Save_Button.AnchorPoint=Vector2.one
		Save_Button.AutoButtonColor=false
		Save_Button.BackgroundTransparency=1
		Save_Button.Image="rbxassetid://78966475852487"
		Save_Button.Position=UDim2_new1_i10_0__966_0
		Save_Button.Size=UDim2_50
		Save_Button.Parent=Window
	end

	Connect(Save_Button.MouseButton1Click,function():()
		SelectExport=not SelectExport
		if SelectExport then
			Save_Button.Image="rbxassetid://131950065573162"
			return
		end
		Save_Button.Image="rbxassetid://78966475852487"
	end)

	--Compression_Label
	temp = Instance.new("TextLabel"); do
		temp.AnchorPoint=Vector2_Half_One
		temp.BackgroundTransparency=1
		temp.FontFace=Font_
		temp.Position=UDim2_fromScale0__1_0__966
		temp.Size=UDim2_fromScale_0_19__0_344
		temp.Text="Compression"
		temp.TextColor3=Color3_Black
		temp.TextSize=16
		temp.TextTruncate=Enum.TextTruncate.SplitWord
		temp.ZIndex=10
		temp.Parent=Window
	end
	local Compression = Instance.new("TextBox") do
		Compression.AnchorPoint=Vector2_Half_One
		Compression.BackgroundColor3=Color3_White
		Compression.BorderSizePixel=0
		Compression.ClearTextOnFocus=false
		Compression.FontFace=Font_
		Compression.Position=UDim2_fromScale0__25_0__966
		Compression.Size=UDim2_fromScale0__1_0__344
		Compression.Text="22"
		Compression.TextColor3=Color3_Black
		Compression.TextSize=50
		Compression.ZIndex=10
		Compression.Parent=Window
	end
	Connect(Compression.FocusLost,function():()
		local num = math.clamp((tonumber(Compression.Text) or 22)//1,-7,22)
		CompressionLvl=num
		Compression.Text=tostring(num)
	end)
	--[Children] {
	temp = Instance.new("UIGradient"); do
		temp.Color=Window_Gradient
		temp.Rotation=-90
		temp.Parent=Compression
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_2
		temp.Transparency=0.9
		temp.ZIndex=9
		temp.Parent=Compression
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_1
		temp.Transparency=0.75
		temp.ZIndex=9
		temp.Parent=Compression
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.Transparency=0.5
		temp.ZIndex=9
		temp.Parent=Compression
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_3
		temp.Transparency=0.95
		temp.ZIndex=9
		temp.Parent=Compression
	end
	--}

	local Binary = Instance.new("TextButton") do
		Binary.AnchorPoint=Vector2_Half_One
		Binary.BackgroundColor3=Color3_White
		Binary.BorderSizePixel=0
		Binary.FontFace=Font_
		Binary.Position=UDim2_fromScale0__25_0__5
		Binary.Size=Ok_Size
		Binary.Text="Binary"
		Binary.TextColor3=Color3_Black
		Binary.TextSize=50
		Binary.TextTruncate=Enum.TextTruncate.SplitWord
		Binary.ZIndex=10
		Binary.Parent=Window
	end
	--[Children] {
	temp = Instance.new("UIGradient"); do
		temp.Color=Window_Gradient
		temp.Rotation=-90
		temp.Parent=Binary
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_2
		temp.Transparency=0.9
		temp.ZIndex=9
		temp.Parent=Binary
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_1
		temp.Transparency=0.75
		temp.ZIndex=9
		temp.Parent=Binary
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.Transparency=0.5
		temp.ZIndex=9
		temp.Parent=Binary
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_3
		temp.Transparency=0.95
		temp.ZIndex=9
		temp.Parent=Binary
	end
	local SelectionStroke = Instance.new("UIStroke") do
		SelectionStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		SelectionStroke.Color=SelectionColor
		SelectionStroke.Thickness=2
		SelectionStroke.ZIndex=10
		SelectionStroke.Parent=Binary
	end
	--}
	Connect(Binary.MouseButton1Click,function():()
		IsBinaryFormat=true
		SelectionStroke.Parent=Binary
	end)

	local JSON = Instance.new("TextButton") do
		JSON.AnchorPoint=Vector2_Half_One
		JSON.BackgroundColor3=Color3_White
		JSON.BorderSizePixel=0
		JSON.FontFace=Font_
		JSON.Position=UDim2_fromScale0__75_0__5
		JSON.Size=Ok_Size
		JSON.Text="JSON"
		JSON.TextColor3=Color3_Black
		JSON.TextSize=50
		JSON.TextTruncate=Enum.TextTruncate.SplitWord
		JSON.ZIndex=10
		JSON.Parent=Window
	end
	Connect(JSON.MouseButton1Click,function():()
		IsBinaryFormat=false
		SelectionStroke.Parent=JSON
	end)
	--[Children] {
	temp = Instance.new("UIGradient"); do
		temp.Color=Window_Gradient
		temp.Rotation=-90
		temp.Parent=JSON
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_2
		temp.Transparency=0.9
		temp.ZIndex=9
		temp.Parent=JSON
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_1
		temp.Transparency=0.75
		temp.ZIndex=9
		temp.Parent=JSON
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.Transparency=0.5
		temp.ZIndex=9
		temp.Parent=JSON
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_3
		temp.Transparency=0.95
		temp.ZIndex=9
		temp.Parent=JSON
	end
	--}
	Connect(Ok.MouseButton1Click,function():()
		Destroy(Bar)
		PlaySound("rbxassetid://105989164103918",2)
		ExportLibrary(IsBinaryFormat,SelectExport,CompressionLvl,true)
	end)
end)

local UDim2_fromScale0__75_0__966 = UDim2.fromScale(0.75,0.966)

local AllowedExtensions = {"yshd","lua","luau","txt","json"};
local GetBinaryContents:index<File,"GetBinaryContents">
GetBinaryContents = function(file:File):string
	local func = file.GetBinaryContents
	GetBinaryContents = func
	return func(file)
end;

--#def_func<Inline>(value:string,headers:{[string]:string},local_headers:{[string]:string})
--[====[
local title,arguments=string.match(value,"^([^;]+);?(.*)$")
local source=local_headers[title] or headers[title]
if not source then error("Inline header not found: "..title) end
local bindings={}::{[string]:string}
for key,expression in string.gmatch(arguments,"([%a_][%w_]*)=([^;]+)") do bindings[key]=expression end
return (string.gsub(source,"@([%a_][%w_]*)@",function(key:string):string
 local expression=bindings[key]
 if not expression then error("Missing inline parameter: "..key) end
 return expression
end))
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
					elseif sign==35 and (word=="include" or word=="header" or word=="def_func" or word=="func" or word=="def_autocomplete" or word=="def_linter" or word=="copy" or word=="live") then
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
							if word=="func" or word=="def_func" or word=="def_autocomplete" or word=="def_linter" then
								argumentAnchor=last+1
								local _,opening=string.find(source,"^[ 	]*%(",last+1)
								if opening then
									parameterStart=opening+1
									local ending=MacroArgumentEnd(source,opening,if word=="func" then inlineEnd else string.find(source,"\n",opening,true))
									if ending then markerEnd=ending;parameter=string.sub(source,parameterStart,ending-1)
									elseif word=="func" then
										markerEnd=(inlineEnd or string.find(source,"\n",opening,true) or length+1)-1
										parameter=string.sub(source,parameterStart,markerEnd);parameterClosed=0
									else markerEnd=0 end
								else parameter="" end
							end
							if markerEnd>0 and (word=="header" or word=="func" or word=="copy" or word=="live") and parameterClosed~=0 then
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
				kind=if directive=="include" then 5 elseif directive=="header" then 6 elseif directive=="def_autocomplete" then 8 elseif directive=="def_linter" then 9 elseif directive=="copy" then 10 elseif directive=="live" then 11 else 7
				content=markerEnd+1
				if isClose then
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
			if kind>=10 then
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
	if synced then SyncedMacroScopes[document]=if type(synced)=="string" and GetText(document)==synced then scopes else nil end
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
	DocumentMacroSources[document]=nil
	DocumentScopes[document]=nil
	SyncedMacroScopes[document]=nil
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
	local cache:{[string]:MacroRun}?=MacroCache
	local sources:{[string]:string}?=MacroSources
	if localSource then
		cache,sources=nil,nil
		if document and AST_[document] then
			cache,sources=DocumentMacros[document],DocumentMacroSources[document]
			if not cache then
				cache,sources={},{}
				DocumentMacros[document],DocumentMacroSources[document]=cache,sources
			end
		end
	end
	local run:MacroRun
	if cache and sources and sources[key]==moduleSource then
		if localSource then return cache[key] end
		run=cache[key]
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
		if cache and sources and (not localSource or document and AST_[document]) then
			cache[key],sources[key]=run,moduleSource
		end
	end
	--Slot zero tracks token dependencies across calls in the same env pass.
	local scopes=if document then DocumentScopes[document] else nil
	if scopes and not scopes[0] then
		local arity,variadic=debug.info(run,"a")
		if arity>=8 or variadic then scopes[0]=1 end
	end
	return run
end
local MacroNamespace=function(sources:{[string]:string},localScope:boolean,document:ScriptDocument?,returns:boolean):MacroFunctions
	local namespace:MacroFunctions={}
	for name,source in sources do
		namespace[name]=function(value,headers,local_headers,global_functions,local_functions,env,apply,ast,index)
			local run=GetMacro(name,if localScope then source else nil,document)
			local success,result,lint=pcall(run,value,headers,local_headers,global_functions,local_functions,env,if apply==nil then returns else apply,ast,index)
			if not success then error("[Include] Function <"..name..">: "..(if type(result)=="string" then result::string elseif type(result)=="number" or type(result)=="boolean" or type(result)=="nil" then tostring(result) else "Non-string error ("..type(result)..")"),0) end
			return result,lint
		end
	end
	return namespace
end
local RunMacro = function(key:string,argument:string?,headers:{[string]:string},functions:{[string]:string},document:ScriptDocument?,line:number,ast:buffer,index:number,ordinal:number,macroIndex:number,returns:boolean,environment:MacroEnvironment?,globalCalls:MacroFunctions?,localCalls:MacroFunctions?):(string?,LintRows?)
	local localSource=functions[key]
	local moduleSource=localSource or Function_List_Code[key]
	if not moduleSource then error("[Include] Function <"..key.."> not found at line "..line,0) end
	local run=GetMacro(key,localSource,document)
	local success,result,lint=pcall(run,argument,Header_List_Code,headers,globalCalls or MacroNamespace(Function_List_Code,false,document,returns),localCalls or MacroNamespace(functions,true,document,returns),environment or {},returns,ast,index)
	local failure:string?=nil
	if not success then failure="[Include] Function <"..key.."> at line "..line..": "..(if type(result)=="string" then result::string elseif type(result)=="number" or type(result)=="boolean" or type(result)=="nil" then tostring(result) else "Non-string error ("..type(result)..")")
	elseif result~=nil and type(result)~="string" then failure="[Include] Function <"..key.."> must return a string or nil" end
	local report=MacroReport
	if returns and ScriptAnalisis_bool and document and report then report(document,ordinal,macroIndex,key,argument or "",moduleSource,headers,if failure then {{1,#(argument or ""),Enum.Severity.Error,failure}} else lint) end
	if failure then error(failure,0) end
	return result,lint
end

local UpdateInclude = function(source:string,ast:buffer,headerDefinitions:Definitions,functionDefinitions:Definitions,document:ScriptDocument?,scopes:ScopeDefinitions?):string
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
	local environment:MacroEnvironment={}
	local globalCalls=MacroNamespace(Function_List_Code,false,document,true)
	local localCalls=MacroNamespace(functions,true,document,true)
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
		local macro=kind==7 or kind==11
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
			local result=RunMacro(key,if scopes and scopes[slot+5]==0 then nil else argument,headers,functions,document,line,ast,p,ordinal,macroIndex,true,environment,globalCalls,localCalls)
			expanded=result or ""
		else
			expanded=headers[key] or Header_List_Code[key]
			if not expanded then error("[Include] Header <"..key.."> not found at line "..line,0) end
		end
		local endContent=lines[last]+buffer.readu32(ast,p+17)-1
		local close=lines[last]+buffer.readu32(ast,p+21)-1
		table.insert(output,string.sub(source,cursor,content-1))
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
		table.insert(output,string.sub(source,endContent,close-1))
		cursor=close
	end
	table.insert(output,string.sub(source,cursor))
	local report=MacroReport
	if ScriptAnalisis_bool and document and report then report(document,0,macroIndex,"","","",headers,nil) end
	return table.concat(output)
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
	local success,expanded=pcall(UpdateInclude,source,ast,headers,functions,doc,scopes)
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
		if doc and AST_[doc] then SyncedMacroScopes[doc]=expanded end
		return expanded
	end)
	if not saved then
		if doc then SyncedMacroScopes[doc]=nil end
		warn("[Include] "..tostring(reason),target);return false
	end
	if not applied then
		if doc then SyncedMacroScopes[doc]=nil end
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
	if string.find("include",keyword,1,true)~=1 and string.find("header",keyword,1,true)~=1 and string.find("def_func",keyword,1,true)~=1 and string.find("def_autocomplete",keyword,1,true)~=1 and string.find("def_linter",keyword,1,true)~=1 and string.find("func",keyword,1,true)~=1 and string.find("copy",keyword,1,true)~=1 and string.find("live",keyword,1,true)~=1 then return response end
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
	if (keyword=="include" or keyword=="func" or keyword=="live") and hasName then
		local range={start={line=lineNumber,character=comment+#prefix+#keyword},["end"]={line=lineNumber,character=character}}
		local macro=keyword=="func" or keyword=="live"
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
				if keyword=="func" then text..="(argument)" end
				local body=if macro then "" else code
				if inline then text..="]]"..body.."--[[\\"..keyword.."]]"
				else text..="\n"..indent..(if body=="" or indent=="" then body else (string.gsub(body,"\n","\n"..indent))).."\n"..indent.."--\\"..keyword end
				table.insert(response.items,{label="<"..name..">",kind=Enum.CompletionItemKind.Value,tags={Enum.CompletionItemTag.TypeCorrect},preselect=true,detail=if macro then "Function" else "Header",documentation={value=origin.." "..name..(if macro then " function" else " file")},codeSample=code,textEdit={insert=range,replace=range,newText=text}})
			end
		end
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
		local text=prefix.."def <"..name..">(value,headers,local_headers,global_functions,local_functions,env,returns,ast,index)\n"..indent.."--[[\n"..indent.."return \"Lol \"..(value or \"\")\n"..indent.."]]"
		table.insert(response.items,{label="def",kind=Enum.CompletionItemKind.Keyword,preselect=true,detail="Local Function Keyword",documentation={value="Per script custom function"},codeSample=text,textEdit={insert=range,replace=range,newText=text}})
	end
	if not inline and string.sub("def_func",1,keywordLength)==keyword then
		local text=prefix.."def_func <"..name..">(value,headers,local_headers,global_functions,local_functions,env,returns,ast,index)\n"..indent.."--[[\n"..indent.."return \"Lol \"..(value or \"\")\n"..indent.."]]"
		table.insert(response.items,{label="def_func",kind=Enum.CompletionItemKind.Keyword,preselect=true,detail="Local Function Keyword",documentation={value="Per script custom function"},codeSample=text,textEdit={insert=range,replace=range,newText=text}})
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
		if (kind==7 or kind==11) and scopes[((p-4)//25+1)*16+4]==-1 then message="Macro calls do not accept separate linter bindings"
		elseif (kind==7 or kind==11) and scopes[((p-4)//25+1)*16+4]==0 then message="Unfinished macro argument list"
		elseif last==0 then message="Unterminated preprocessor directive"
		elseif last==first and buffer.readu32(ast,p+17)==content and buffer.readu32(ast,p+21)==content then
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
	local imported:JSON_Export?=nil
	local binary:buffer?=nil
	local delay:number,volume:number,syncPath:string
	local autoSave:boolean,analysis:boolean,volumeEnabled:boolean
	local firstByte=if type(input)=="string" then string.find(input,"%S") else 1
	if not firstByte then return false end
	if type(input)=="string" and string.byte(input,firstByte)==123 then
		local success,decoded=pcall(function():JSON_Export
			local decoded:JSON_Export=JSONDecode(HttpService,input)
			--#include<ValidateJSONLibrary>
			if type(decoded)~="table" then error("Invalid library settings",0) end
			local path=decoded.Path
			if type(path)~="string" or #path>255 or not utf8.len(path) then error("Invalid export path",0) end
			if type(decoded.SaveDelay)~="number" or decoded.SaveDelay<1 or decoded.SaveDelay>256 or decoded.SaveDelay%1~=0 then error("SaveDelay must be 1..256",0) end
			if type(decoded.SoundVolumeMult)~="number" or not (decoded.SoundVolumeMult>=0 and decoded.SoundVolumeMult<=1) then error("Invalid volume",0) end
			if type(decoded.AutoSave)~="boolean" or type(decoded.Analysis)~="boolean" or type(decoded.VolumeEnabled)~="boolean" or type(decoded.Headers)~="table" then error("Invalid library settings",0) end
			if type(decoded.Functions)~="table" or type(decoded.AutoCompleters)~="table" or type(decoded.Linters)~="table" then error("Invalid provider/function list",0) end
			for section=1,4 do
				local entries=if section==1 then decoded.Headers elseif section==2 then decoded.Functions elseif section==3 then decoded.AutoCompleters else decoded.Linters
				for _,entry in entries do
					if type(entry)~="table" or type(entry.Title)~="string" or #entry.Title==0 or #entry.Title>255 or not utf8.len(entry.Title) or string.find(entry.Title,"[\r\n]") or string.find(entry.Title,"[<>]") and not string.find("<"..entry.Title..">","^%b<>$") or type(entry.Code)~="string" or not utf8.len(entry.Code) then error("Invalid library entry",0) end
				end
			end
			--\include
			return decoded
		end)
		if not success then warn("[Include] Import failed: "..tostring(decoded));return false end
		imported=decoded
		delay,volume,syncPath=decoded.SaveDelay,decoded.SoundVolumeMult,decoded.Path
		autoSave,analysis,volumeEnabled=decoded.AutoSave,decoded.Analysis,decoded.VolumeEnabled
	else
		if type(input)=="string" and string.find(input,"%s") then input=string.gsub(input,"%s","") end
		local success,buff,saveDelay,flags,soundVolume,importPath=pcall(ReadBinaryLibrary,input)
		if not success then warn("[Include] Import failed: "..tostring(buff));return false end
		binary=buff
		delay,volume,syncPath=saveDelay,soundVolume,importPath
		autoSave,analysis,volumeEnabled=bit32.btest(flags,1),bit32.btest(flags,2),bit32.btest(flags,4)
	end
	table.clear(MacroCache)
	table.clear(MacroSources)
	if AutoSave then task.cancel(SaveThread) end
	SaveDelay=delay
	AutoSave=autoSave
	VolumeEnabled=volumeEnabled
	SoundVolumeMult=volume
	if AutoSave then SaveThread=task.delay(SaveDelay,AutoSave_Function) end
	SetScriptAnalysis(analysis)
	if not Merge then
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
	local Font_ = Font_
	local SkipMerge_Conflict = false--If false then override existing matches
	local Merge = false

	local Window,Bar = CreateWindow("Include: Import Data")
	local Paste = Instance.new("TextButton") do
		Paste.AnchorPoint=Vector2_Half_One
		Paste.BackgroundColor3=Color3_White
		Paste.BorderSizePixel=0
		Paste.FontFace=Font_
		Paste.Position=UDim2_fromScale0__25_0__966
		Paste.Size=Ok_Size
		Paste.Text="Paste"
		Paste.TextColor3=Color3_Black
		Paste.TextSize=50
		Paste.ZIndex=10
		Paste.Parent=Window
	end
	--[Children] {
	local temp = Instance.new("UIGradient") do
		temp.Color=Window_Gradient
		temp.Rotation=-90
		temp.Parent=Paste
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_2
		temp.Transparency=0.9
		temp.ZIndex=9
		temp.Parent=Paste
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_1
		temp.Transparency=0.75
		temp.ZIndex=9
		temp.Parent=Paste
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.Transparency=0.5
		temp.ZIndex=9
		temp.Parent=Paste
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_3
		temp.Transparency=0.95
		temp.ZIndex=9
		temp.Parent=Paste
	end

	local Browse = Instance.new("TextButton") do
		Browse.AnchorPoint=Vector2_Half_One
		Browse.BackgroundColor3=Color3_White
		Browse.BorderSizePixel=0
		Browse.FontFace=Font_
		Browse.Position=UDim2_fromScale0__75_0__966
		Browse.Size=Ok_Size
		Browse.Text="Browse"
		Browse.TextColor3=Color3_Black
		Browse.TextSize=50
		Browse.ZIndex=10
		Browse.Parent=Window
	end
	--[Children] {
	temp = Instance.new("UIGradient"); do
		temp.Color=Window_Gradient
		temp.Rotation=-90
		temp.Parent=Browse
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_2
		temp.Transparency=0.9
		temp.ZIndex=9
		temp.Parent=Browse
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_1
		temp.Transparency=0.75
		temp.ZIndex=9
		temp.Parent=Browse
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.Transparency=0.5
		temp.ZIndex=9
		temp.Parent=Browse
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_3
		temp.Transparency=0.95
		temp.ZIndex=9
		temp.Parent=Browse
	end
	local Text_Label  = Instance.new("TextLabel") do
		Text_Label.AnchorPoint=Vector2_Half_Zero
		Text_Label.BackgroundTransparency=1
		Text_Label.FontFace=Font_
		Text_Label.Position=AreYouSure_Pos
		Text_Label.Size=AreYouSure_Size
		Text_Label.Text="Select or Paste Save"
		Text_Label.TextColor3=Color3_Black
		Text_Label.TextSize=40
		Text_Label.ZIndex=10
		Text_Label.Parent=Window
	end
	local Icon_real = Instance.new("ImageLabel") do
		Icon_real.AnchorPoint=Vector2_Half
		Icon_real.BackgroundTransparency=1
		Icon_real.Image="rbxassetid://116737068396089"
		Icon_real.Position=Warning_Pos
		Icon_real.Size=Warning_Size
		Icon_real.ZIndex=10
		Icon_real.Parent=Window
	end
	local Merge_Overide = Instance.new("TextButton") do
		Merge_Overide.AnchorPoint=Vector2_Half_One
		Merge_Overide.BackgroundColor3=Color3_White
		Merge_Overide.BorderSizePixel=0
		Merge_Overide.FontFace=Font_
		Merge_Overide.Position=UDim2_fromScale0__25_0__5
		Merge_Overide.Size=Ok_Size
		Merge_Overide.Text="Override"
		Merge_Overide.TextColor3=Color3_Black
		Merge_Overide.TextSize=50
		Merge_Overide.TextTruncate=Enum.TextTruncate.SplitWord
		Merge_Overide.ZIndex=10
		Merge_Overide.Visible=false
		Merge_Overide.Parent=Window
	end
	--[Children] {
	temp = Instance.new("UIGradient"); do
		temp.Color=Window_Gradient
		temp.Rotation=-90
		temp.Parent=Merge_Overide
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_2
		temp.Transparency=0.9
		temp.ZIndex=9
		temp.Parent=Merge_Overide
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_1
		temp.Transparency=0.75
		temp.ZIndex=9
		temp.Parent=Merge_Overide
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.Transparency=0.5
		temp.ZIndex=9
		temp.Parent=Merge_Overide
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_3
		temp.Transparency=0.95
		temp.ZIndex=9
		temp.Parent=Merge_Overide
	end
	local SelectionStroke = Instance.new("UIStroke") do
		SelectionStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		SelectionStroke.Color=SelectionColor
		SelectionStroke.Thickness=2
		SelectionStroke.ZIndex=10
		SelectionStroke.Parent=Merge_Overide
	end
	--}
	Connect(Merge_Overide.MouseButton1Click,function():()
		SkipMerge_Conflict=false
		SelectionStroke.Parent=Merge_Overide
	end)

	local Mergle_Skip = Instance.new("TextButton") do
		Mergle_Skip.AnchorPoint=Vector2_Half_One
		Mergle_Skip.BackgroundColor3=Color3_White
		Mergle_Skip.BorderSizePixel=0
		Mergle_Skip.FontFace=Font_
		Mergle_Skip.Position=UDim2_fromScale0__75_0__5
		Mergle_Skip.Size=Ok_Size
		Mergle_Skip.Text="Skip"
		Mergle_Skip.TextColor3=Color3_Black
		Mergle_Skip.TextSize=50
		Mergle_Skip.TextTruncate=Enum.TextTruncate.SplitWord
		Mergle_Skip.ZIndex=10
		Mergle_Skip.Visible=false
		Mergle_Skip.Parent=Window
	end
	Connect(Mergle_Skip.MouseButton1Click,function():()
		SkipMerge_Conflict=true
		SelectionStroke.Parent=Mergle_Skip
	end)
	--[Children] {
	temp = Instance.new("UIGradient"); do
		temp.Color=Window_Gradient
		temp.Rotation=-90
		temp.Parent=Mergle_Skip
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_2
		temp.Transparency=0.9
		temp.ZIndex=9
		temp.Parent=Mergle_Skip
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_1
		temp.Transparency=0.75
		temp.ZIndex=9
		temp.Parent=Mergle_Skip
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.Transparency=0.5
		temp.ZIndex=9
		temp.Parent=Mergle_Skip
	end
	temp = Instance.new("UIStroke"); do
		temp.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		temp.BorderOffset=UDim_new_0_3
		temp.Transparency=0.95
		temp.ZIndex=9
		temp.Parent=Mergle_Skip
	end
	--}
	local MergeOrReplace = Instance.new("ImageButton") do
		MergeOrReplace.AnchorPoint=Vector2_Half_One
		MergeOrReplace.BackgroundTransparency=1
		MergeOrReplace.Image="rbxassetid://93215350369553"
		MergeOrReplace.Position=Ok_Pos
		MergeOrReplace.Size=UDim2_50
		MergeOrReplace.Parent=Window
	end
	Connect(MergeOrReplace.MouseButton1Click,function():()
		local _Merge = not Merge
		Merge=_Merge
		if _Merge then
			MergeOrReplace.Image="rbxassetid://95977477286688"
			Merge_Overide.Visible=true
			Mergle_Skip.Visible=true
			Icon_real.Visible=false
			Text_Label.Visible=false
			return
		end
		MergeOrReplace.Image="rbxassetid://93215350369553"
		Merge_Overide.Visible=false
		Mergle_Skip.Visible=false
		Icon_real.Visible=true
		Text_Label.Visible=true
	end)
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
				if not ImportLibrary(GetText(changed),Merge,SkipMerge_Conflict) then return end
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
		if not file then
			Destroy(Bar)
			return
		end
		if ImportLibrary(GetBinaryContents(file::File),Merge,SkipMerge_Conflict) then Destroy(Bar) end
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
	table.clear(DocumentMacroSources)
	table.clear(MacroCache)
	table.clear(MacroSources)
	table.clear(AnalysisResponses);table.clear(AnalysisWorkers);table.clear(AnalysisDirty)
	table.clear(AST_)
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
	local globalCompleterRuns={}::{[string]:ProviderRun}
	local globalLinterRuns={}::{[string]:ProviderRun}
	local globalCompleterSources={}::{[string]:string}
	local globalLinterSources={}::{[string]:string}
	local globalCompleterErrors={}::{[string]:string}
	local globalLinterErrors={}::{[string]:string}
	local localProviderRuns={}::{[ScriptDocument]:{{[string]:ProviderRun}}}
	local localSources={}::{[ScriptDocument]:{{[string]:string}}}
	local localErrors={}::{[ScriptDocument]:{{[string]:string}}}
	local definitionsSeen={}::{[ScriptDocument]:Definitions}
	local localCodes={}::{[ScriptDocument]:{{[string]:string}}}
	local scopesSeen={}::{[ScriptDocument]:ScopeDefinitions}
	local lineTexts={}::{[ScriptDocument]:{[number]:string}}
	local lineStarts={}::{[ScriptDocument]:{[number]:{number}}}
	local lintTexts={}::{[ScriptDocument]:{[number]:string}}
	local lintCodes={}::{[ScriptDocument]:{[number]:string}}
	local lintNames={}::{[ScriptDocument]:{[number]:string}}
	local lintOwners={}::{[ScriptDocument]:{[number]:number}}
	local lintRevisions={}::{[ScriptDocument]:{[number]:number}}
	local lintHeaders={}::{[ScriptDocument]:{[number]:{[string]:string}}}
	local lintResults={}::{[ScriptDocument]:{[number]:FlatLint}}
	local macroOrders={}::{[ScriptDocument]:{number}}
	local macroFunctionsSeen={}::{[ScriptDocument]:{[string]:string}}
	local revision=0
	local EmptyValues={}::{[string]:string}

	--#header<DropDocument>
--[====[localProviderRuns[@document@]=nil;localSources[@document@]=nil;localErrors[@document@]=nil
definitionsSeen[@document@]=nil;localCodes[@document@]=nil
lineTexts[@document@]=nil;lineStarts[@document@]=nil;scopesSeen[@document@]=nil
lintTexts[@document@]=nil;lintCodes[@document@]=nil;lintNames[@document@]=nil
lintRevisions[@document@]=nil;lintHeaders[@document@]=nil;lintResults[@document@]=nil;lintOwners[@document@]=nil;macroOrders[@document@]=nil;macroFunctionsSeen[@document@]=nil]====]
	local closeConnection=Connect(ScriptEditorService.TextDocumentDidClose,function(document:ScriptDocument):()
		--#func<Inline>(DropDocument;document=document)
		localProviderRuns[document]=nil;localSources[document]=nil;localErrors[document]=nil
		definitionsSeen[document]=nil;localCodes[document]=nil
		lineTexts[document]=nil;lineStarts[document]=nil;scopesSeen[document]=nil
		lintTexts[document]=nil;lintCodes[document]=nil;lintNames[document]=nil
		lintRevisions[document]=nil;lintHeaders[document]=nil;lintResults[document]=nil;lintOwners[document]=nil;macroOrders[document]=nil;macroFunctionsSeen[document]=nil
		--\func
	end)
	LibraryChanged=function():()
		table.clear(SyncedMacroScopes)
		table.clear(AnalysisResponses)
		for document in AnalysisWorkers do AnalysisDirty[document]=true end
		revision+=1
		for name,source in globalCompleterSources do
			if LibrarySources[3][name]~=source then
				globalCompleterRuns[name]=nil
				globalCompleterSources[name]=nil;globalCompleterErrors[name]=nil
			end
		end
		for name,source in globalLinterSources do
			if LibrarySources[4][name]~=source then
				globalLinterRuns[name]=nil
				globalLinterSources[name]=nil;globalLinterErrors[name]=nil
			end
		end
	end
	ProviderUnload=function():()
		Disconnect(closeConnection)
		table.clear(localProviderRuns);table.clear(localSources);table.clear(localErrors)
		table.clear(globalCompleterRuns);table.clear(globalCompleterSources);table.clear(globalCompleterErrors)
		table.clear(globalLinterRuns);table.clear(globalLinterSources);table.clear(globalLinterErrors)
		table.clear(scopesSeen);table.clear(lineTexts);table.clear(lineStarts)
		table.clear(macroFunctionsSeen);table.clear(macroOrders);table.clear(lintResults);table.clear(lintTexts);table.clear(lintCodes);table.clear(lintNames)
		table.clear(lintRevisions);table.clear(lintHeaders);table.clear(lintOwners);table.clear(definitionsSeen);table.clear(localCodes)
	end

	--#header<PruneScopes>
--[====[if scopesSeen[@document@]~=@scopes@ then
scopesSeen[@document@]=@scopes@
if lineTexts[@document@] then
 for ordinal,text in lineTexts[@document@] do
  if @scopes@[ordinal*16]~=text then lineTexts[@document@][ordinal]=nil;lineStarts[@document@][ordinal]=nil end
 end
end
if lintTexts[@document@] then
 for ordinal,text in lintTexts[@document@] do
  if ordinal>0 and @scopes@[ordinal*16]~=text then
   lintTexts[@document@][ordinal]=nil;lintResults[@document@][ordinal]=nil;lintCodes[@document@][ordinal]=nil
   lintNames[@document@][ordinal]=nil;lintOwners[@document@][ordinal]=nil;lintRevisions[@document@][ordinal]=nil;lintHeaders[@document@][ordinal]=nil
  end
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
 local documentSources=localSources[@document@]
 if documentSources then
  local documentRuns,documentErrors=localProviderRuns[@document@],localErrors[@document@]
  for providerKindIndex=1,2 do
   local sources,runs,errors=documentSources[providerKindIndex],documentRuns[providerKindIndex],documentErrors[providerKindIndex]
   local current=@codes@[providerKindIndex]
   for providerName,source in sources do
    if current[providerName]~=source then
     runs[providerName]=nil;sources[providerName]=nil;errors[providerName]=nil
    end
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
 local providerFunctions,sources,errors=globalCompleterRuns,globalCompleterSources,globalCompleterErrors
 if @kind@==2 then providerFunctions,sources,errors=globalLinterRuns,globalLinterSources,globalLinterErrors end
 local owner=if @run@LocalSource and @document@ and AST_[@document@] then @document@ else nil
 local cacheable=not @run@LocalSource or owner~=nil
 if owner then
  if not localProviderRuns[owner] then localProviderRuns[owner]={{},{}};localSources[owner]={{},{}};localErrors[owner]={{},{}} end
  providerFunctions=localProviderRuns[owner][@kind@];sources=localSources[owner][@kind@];errors=localErrors[owner][@kind@]
 end
 if cacheable and sources[@name@]==@code@ then
  @run@=providerFunctions[@name@]
  @problem@=errors[@name@]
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
   providerFunctions[@name@]=@run@
   sources[@name@]=@code@
   errors[@name@]=@problem@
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
 local providerFunctions,sources,errors=globalCompleterRuns,globalCompleterSources,globalCompleterErrors
 if 1==2 then providerFunctions,sources,errors=globalLinterRuns,globalLinterSources,globalLinterErrors end
 local owner=if helperRunLocalSource and @document@ and AST_[@document@] then @document@ else nil
 local cacheable=not helperRunLocalSource or owner~=nil
 if owner then
  if not localProviderRuns[owner] then localProviderRuns[owner]={{},{}};localSources[owner]={{},{}};localErrors[owner]={{},{}} end
  providerFunctions=localProviderRuns[owner][1];sources=localSources[owner][1];errors=localErrors[owner][1]
 end
 if cacheable and sources[helperName]==helperCode then
  helperRun=providerFunctions[helperName]
  helperProblem=errors[helperName]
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
   providerFunctions[helperName]=helperRun
   sources[helperName]=helperCode
   errors[helperName]=helperProblem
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
if @document@ and lineTexts[@document@] and lineTexts[@document@][@ordinal@]==@text@ then
 @lines@=lineStarts[@document@][@ordinal@]
else
@lines@={1}
local nextLine=string.find(@text@,"\n",1,true)
while nextLine do table.insert(@lines@,nextLine+1);nextLine=string.find(@text@,"\n",nextLine+1,true) end
if @document@ and AST_[@document@] then
 if not lineTexts[@document@] then lineTexts[@document@]={};lineStarts[@document@]={} end
 lineTexts[@document@][@ordinal@]=@text@;lineStarts[@document@][@ordinal@]=@lines@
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
--[====[if not lintTexts[@document@] then lintTexts[@document@]={};lintCodes[@document@]={};lintNames[@document@]={};lintRevisions[@document@]={};lintHeaders[@document@]={};lintResults[@document@]={};lintOwners[@document@]={} end
lintTexts[@document@][@ordinal@]=@text@;lintCodes[@document@][@ordinal@]=@code@;lintNames[@document@][@ordinal@]=@name@
lintRevisions[@document@][@ordinal@]=revision;lintHeaders[@document@][@ordinal@]=@dependency@;lintResults[@document@][@ordinal@]=@result@;lintOwners[@document@][@ordinal@]=@owner@]====]
	MacroReport=function(document:ScriptDocument,ordinal:number,macroIndex:number,name:string,text:string,code:string,headers:{[string]:string},rows:LintRows?):()
		local scopes=DocumentScopes[document]
		if ordinal==0 then
			if not AST_[document] or not scopes then return end
			local order={}::{number}
			for i=1,buffer.readu32(AST_[document],0) do
				if scopes[i*16+4]==1 and scopes[i*16+8]~="" then table.insert(order,scopes[i*16+5]::number) end
			end
			local previous=macroOrders[document]
			if previous and lintTexts[document] then
				for i=macroIndex+1,#previous do
					local index=-i
					lintTexts[document][index]=nil;lintResults[document][index]=nil;lintCodes[document][index]=nil;lintNames[document][index]=nil;lintOwners[document][index]=nil;lintRevisions[document][index]=nil;lintHeaders[document][index]=nil
				end
			end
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
		if not lintTexts[document] then lintTexts[document]={};lintCodes[document]={};lintNames[document]={};lintRevisions[document]={};lintHeaders[document]={};lintResults[document]={};lintOwners[document]={} end
		lintTexts[document][-macroIndex]=text;lintCodes[document][-macroIndex]=code;lintNames[document][-macroIndex]=name
		lintRevisions[document][-macroIndex]=revision;lintHeaders[document][-macroIndex]=headers;lintResults[document][-macroIndex]=clean;lintOwners[document][-macroIndex]=(if ResolvedFunctions[document] and ResolvedFunctions[document][name]~=nil then 1 else 0)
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
			if lineTexts[document] then
				for ordinal,text in lineTexts[document] do
					if scopes[ordinal*16]~=text then lineTexts[document][ordinal]=nil;lineStarts[document][ordinal]=nil end
				end
			end
			if lintTexts[document] then
				for ordinal,text in lintTexts[document] do
					if ordinal>0 and scopes[ordinal*16]~=text then
						lintTexts[document][ordinal]=nil;lintResults[document][ordinal]=nil;lintCodes[document][ordinal]=nil
						lintNames[document][ordinal]=nil;lintOwners[document][ordinal]=nil;lintRevisions[document][ordinal]=nil;lintHeaders[document][ordinal]=nil
					end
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
			if document and lineTexts[document] and lineTexts[document][ordinal]==text then
				lines=lineStarts[document][ordinal]
			else
				lines={1}
				local nextLine=string.find(text,"\n",1,true)
				while nextLine do table.insert(lines,nextLine+1);nextLine=string.find(text,"\n",nextLine+1,true) end
				if document and AST_[document] then
					if not lineTexts[document] then lineTexts[document]={};lineStarts[document]={} end
					lineTexts[document][ordinal]=text;lineStarts[document][ordinal]=lines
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
				elseif last==0 and request.position.character>after or last>0 and string.byte(line,after)~=(if kind==7 then 41 elseif kind==6 then 93 else 45) or string.sub(line,column,after-1)~=string.sub(text,start,finish) then
					if kind==7 and localLine==1 then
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
						local documentSources=localSources[document]
						if documentSources then
							local documentRuns,documentErrors=localProviderRuns[document],localErrors[document]
							for providerKindIndex=1,2 do
								local sources,runs,errors=documentSources[providerKindIndex],documentRuns[providerKindIndex],documentErrors[providerKindIndex]
								local current=codes[providerKindIndex]
								for providerName,source in sources do
									if current[providerName]~=source then
										runs[providerName]=nil;sources[providerName]=nil;errors[providerName]=nil
									end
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
				local providerFunctions,sources,errors=globalCompleterRuns,globalCompleterSources,globalCompleterErrors
				if 1==2 then providerFunctions,sources,errors=globalLinterRuns,globalLinterSources,globalLinterErrors end
				local owner=if runLocalSource and document and AST_[document] then document else nil
				local cacheable=not runLocalSource or owner~=nil
				if owner then
					if not localProviderRuns[owner] then localProviderRuns[owner]={{},{}};localSources[owner]={{},{}};localErrors[owner]={{},{}} end
					providerFunctions=localProviderRuns[owner][1];sources=localSources[owner][1];errors=localErrors[owner][1]
				end
				if cacheable and sources[name]==_providerCode then
					run=providerFunctions[name]
					_failure=errors[name]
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
						providerFunctions[name]=run
						sources[name]=_providerCode
						errors[name]=_failure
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
						local providerFunctions,sources,errors=globalCompleterRuns,globalCompleterSources,globalCompleterErrors
						if 1==2 then providerFunctions,sources,errors=globalLinterRuns,globalLinterSources,globalLinterErrors end
						local owner=if helperRunLocalSource and document and AST_[document] then document else nil
						local cacheable=not helperRunLocalSource or owner~=nil
						if owner then
							if not localProviderRuns[owner] then localProviderRuns[owner]={{},{}};localSources[owner]={{},{}};localErrors[owner]={{},{}} end
							providerFunctions=localProviderRuns[owner][1];sources=localSources[owner][1];errors=localErrors[owner][1]
						end
						if cacheable and sources[helperName]==helperCode then
							helperRun=providerFunctions[helperName]
							helperProblem=errors[helperName]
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
								providerFunctions[helperName]=helperRun
								sources[helperName]=helperCode
								errors[helperName]=helperProblem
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
						local providerFunctions,sources,errors=globalCompleterRuns,globalCompleterSources,globalCompleterErrors
						if 1==2 then providerFunctions,sources,errors=globalLinterRuns,globalLinterSources,globalLinterErrors end
						local owner=if helperRunLocalSource and document and AST_[document] then document else nil
						local cacheable=not helperRunLocalSource or owner~=nil
						if owner then
							if not localProviderRuns[owner] then localProviderRuns[owner]={{},{}};localSources[owner]={{},{}};localErrors[owner]={{},{}} end
							providerFunctions=localProviderRuns[owner][1];sources=localSources[owner][1];errors=localErrors[owner][1]
						end
						if cacheable and sources[helperName]==helperCode then
							helperRun=providerFunctions[helperName]
							helperProblem=errors[helperName]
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
								providerFunctions[helperName]=helperRun
								sources[helperName]=helperCode
								errors[helperName]=helperProblem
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
				if not string.find(raw,"^%-%-%[=*%[#func[ \t]*<") and not string.find(raw,"^%-%-#func[ \t]*<") then return false end
				owner,shift=p,#raw-#before
				before=raw
				comment=1
				break
			end
		end
		if not comment then return false end
		local _,wordEnd,directive=string.find(before,"#([%a_]+)",comment)
		if directive~="header" and directive~="copy" and directive~="func" and directive~="live" then return false end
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
		if directive=="func" then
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
		if kind==2 and (directive=="func" or directive=="live" and rootNameEnd~=(rootNameStart::number)+1) then return true end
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
					local documentSources=localSources[document]
					if documentSources then
						local documentRuns,documentErrors=localProviderRuns[document],localErrors[document]
						for providerKindIndex=1,2 do
							local sources,runs,errors=documentSources[providerKindIndex],documentRuns[providerKindIndex],documentErrors[providerKindIndex]
							local current=codes[providerKindIndex]
							for providerName,source in sources do
								if current[providerName]~=source then
									runs[providerName]=nil;sources[providerName]=nil;errors[providerName]=nil
								end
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
				if lineTexts[document] then
					for ordinal,text in lineTexts[document] do
						if scopes[ordinal*16]~=text then lineTexts[document][ordinal]=nil;lineStarts[document][ordinal]=nil end
					end
				end
				if lintTexts[document] then
					for ordinal,text in lintTexts[document] do
						if ordinal>0 and scopes[ordinal*16]~=text then
							lintTexts[document][ordinal]=nil;lintResults[document][ordinal]=nil;lintCodes[document][ordinal]=nil
							lintNames[document][ordinal]=nil;lintOwners[document][ordinal]=nil;lintRevisions[document][ordinal]=nil;lintHeaders[document][ordinal]=nil
						end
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
			if not document or not order or order[count]~=scopes[slot+5] or not lintTexts[document] or lintTexts[document][-count]~=scopes[slot] or lintCodes[document][-count]~=code or lintNames[document][-count]~=name or lintOwners[document][-count]~=(if functionValues[name]~=nil then 1 else 0) or lintRevisions[document][-count]~=revision or lintHeaders[document][-count]~=headerValues then replay=true end
		end
		if order and #order~=count then replay=true end
		local environment:MacroEnvironment={}
		local globalCalls=if replay and not suppressMacros then MacroNamespace(Function_List_Code,false,document,false) else nil
		local localCalls=if replay and not suppressMacros then MacroNamespace(functionValues,true,document,false) else nil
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
							local documentSources=localSources[document]
							if documentSources then
								local documentRuns,documentErrors=localProviderRuns[document],localErrors[document]
								for providerKindIndex=1,2 do
									local sources,runs,errors=documentSources[providerKindIndex],documentRuns[providerKindIndex],documentErrors[providerKindIndex]
									local current=codes[providerKindIndex]
									for providerName,source in sources do
										if current[providerName]~=source then
											runs[providerName]=nil;sources[providerName]=nil;errors[providerName]=nil
										end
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
					local providerFunctions,sources,errors=globalCompleterRuns,globalCompleterSources,globalCompleterErrors
					if providerKind==2 then providerFunctions,sources,errors=globalLinterRuns,globalLinterSources,globalLinterErrors end
					local owner=if providerLocalSource and document and AST_[document] then document else nil
					local cacheable=not providerLocalSource or owner~=nil
					if owner then
						if not localProviderRuns[owner] then localProviderRuns[owner]={{},{}};localSources[owner]={{},{}};localErrors[owner]={{},{}} end
						providerFunctions=localProviderRuns[owner][providerKind];sources=localSources[owner][providerKind];errors=localErrors[owner][providerKind]
					end
					if cacheable and sources[name]==source then
						provider=providerFunctions[name]
						problem=errors[name]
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
							providerFunctions[name]=provider
							sources[name]=source
							errors[name]=problem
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
			local macro=(kind==7 or kind==11) and scopes[slot+4]==1 and scopes[slot+8]~=""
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
			if (not macro or not replay or suppressMacros) and document and lintTexts[document] and lintTexts[document][cacheIndex]==text and lintCodes[document][cacheIndex]==code and lintNames[document][cacheIndex]==name and lintOwners[document][cacheIndex]==owner and lintRevisions[document][cacheIndex]==revision and lintHeaders[document][cacheIndex]==dependency then result=lintResults[document][cacheIndex] end
			if not result then
				--Sync already executed macros. Their generated text must not trigger another call.
				if macro and (not document or suppressMacros and synced~=scopes) then continue end
				local success:boolean
				local rows:unknown
				if macro and suppressMacros then success=true;rows=nil
				elseif macro then
					local output:unknown
					success,output,rows=pcall(RunMacro,name,if scopes[slot+5]==0 then nil else text,headerValues,functionValues,document,buffer.readu32(ast,p+1),ast,p,ordinal,macroIndex,false,environment,globalCalls,localCalls)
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
					if not lintTexts[document] then lintTexts[document]={};lintCodes[document]={};lintNames[document]={};lintRevisions[document]={};lintHeaders[document]={};lintResults[document]={};lintOwners[document]={} end
					lintTexts[document][cacheIndex]=text;lintCodes[document][cacheIndex]=code;lintNames[document][cacheIndex]=name
					lintRevisions[document][cacheIndex]=revision;lintHeaders[document][cacheIndex]=dependency;lintResults[document][cacheIndex]=(result::FlatLint);lintOwners[document][cacheIndex]=owner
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
			if document and lineTexts[document] and lineTexts[document][ordinal]==text then
				lintLines=lineStarts[document][ordinal]
			else
				lintLines={1}
				local nextLine=string.find(text,"\n",1,true)
				while nextLine do table.insert(lintLines,nextLine+1);nextLine=string.find(text,"\n",nextLine+1,true) end
				if document and AST_[document] then
					if not lineTexts[document] then lineTexts[document]={};lineStarts[document]={} end
					lineTexts[document][ordinal]=text;lineStarts[document][ordinal]=lintLines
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
			if order and lintTexts[document] then
				for i=macroIndex+1,#order do
					local index=-i
					lintTexts[document][index]=nil;lintResults[document][index]=nil;lintCodes[document][index]=nil;lintNames[document][index]=nil;lintOwners[document][index]=nil;lintRevisions[document][index]=nil;lintHeaders[document][index]=nil
				end
			end
			if scopes[0]==2 then scopes[0]=1 end
			macroOrders[document]=nextOrder;macroFunctionsSeen[document]=functionValues
		end
	end
	--Public automation functions; library tables remain private.
	do
		local erasePrompt:ImageButton?=nil
		ExportLibrary=function(binary:boolean,selectEditor:boolean,level:number?,showEditor:boolean?):string
			local data:string
			if binary then data=buffer.tostring(Base64Encode(EncodingService,CompressBuffer(EncodingService,SerializeLibrary(),Enum.CompressionAlgorithm.Zstd,level or 22)))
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
 if @section@==2 then MacroCache[existing]=nil;MacroSources[existing]=nil end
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
if @section@==2 then MacroCache[existing]=nil;MacroSources[existing]=nil end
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
					if 1==2 then MacroCache[existing]=nil;MacroSources[existing]=nil end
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
				if 1==2 then MacroCache[existing]=nil;MacroSources[existing]=nil end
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
					if 2==2 then MacroCache[existing]=nil;MacroSources[existing]=nil end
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
				if 2==2 then MacroCache[existing]=nil;MacroSources[existing]=nil end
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
					if 3==2 then MacroCache[existing]=nil;MacroSources[existing]=nil end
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
				if 3==2 then MacroCache[existing]=nil;MacroSources[existing]=nil end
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
					if 4==2 then MacroCache[existing]=nil;MacroSources[existing]=nil end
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
				if 4==2 then MacroCache[existing]=nil;MacroSources[existing]=nil end
				local notify=LibraryChanged;if notify then notify() end
				RefreshLibrary()
				return true
				--\func
			end,
			Load=function(value:string|LuaSourceContainer,merge:boolean?,skipConflicts:boolean?):boolean
				return ImportLibrary(if type(value)=="string" then value else GetEditorSource(ScriptEditorService,value),merge==true,skipConflicts==true)
			end,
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