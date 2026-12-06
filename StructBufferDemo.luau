--!strict
--!optimize 2
--MyStruct IS the buffer. StructEnv expands declarations and field assignments.

--#def_autocomplete<StructTypes>(value:string?, written:string, position:number)
--[==[
local prefix=string.sub(written,1,position-1)
local word=string.match(prefix,"[%w_]*$") or ""
local line=string.match(string.sub(prefix,1,#prefix-#word),"[^\n]*$") or ""
if string.find(line,"%S") then return nil end
local items={}::{{number|string}}
for _,name in {"U8","I8","U16","I16","U32","I32","F32","F64","bitpack(1)"} do table.insert(items,{position-#word,position-1,name,name}) end
return items
]==]

--#def_linter<StructABI>(text:string)
--[==[
type Lint={number|string|Enum.Severity}
local Number=function(text:string,operation:string,width:number):number?
	local value=tonumber(text)
	if not value or value~=value or math.abs(value)==math.huge then return nil end
	if operation=="f64" then return value end
	if operation=="f32" then return if math.abs(value)<=3.4028234663852886e38 then value else nil end
	local signed=string.sub(operation,1,1)=="i"
	local minimum=if signed then -2^(width-1) else 0
	local maximum=if signed then 2^(width-1)-1 else 2^width-1
	return if value%1==0 and value>=minimum and value<=maximum then value else nil
end
local Schema=function(text:string):(number,{string},{string},{number},{number},{number},{Lint})
	local names={}::{string}
	local operations={}::{string}
	local offsets={}::{number}
	local widths={}::{number}
	local defaults={}::{number}
	local errors={}::{Lint}
	local _,opening=string.find(text,"^%s*struct%s*{")
	local closing=if opening then string.find(text,"}%s*$",opening+1) else nil
	if not opening or not closing then return 0,names,operations,offsets,widths,defaults,{{1,#text,Enum.Severity.Error,"Expected struct { ... }"}} end
	local types={"U8","I8","U16","I16","U32","I32","F32","F64"}
	local bits={8,8,16,16,32,32,32,64}
	local ops={"u8","i8","u16","i16","u32","i32","f32","f64"}
	local cursor=0
	local first=opening+1
	while first<closing do
		local finish=math.min(string.find(text,"\n",first,true) or closing,closing)
		local line=string.sub(text,first,finish-1)
		local comment=string.find(line,"--",1,true)
		if comment then line=string.sub(line,1,comment-1) end
		if string.find(line,"%S") then
			local _,last,kind=string.find(line,"^%s*([A-Za-z_][A-Za-z0-9_]*)")
			local typeStart=first+(string.find(line,"%S") or 1)-1
			local typeEnd=first+(last or #line)-1
			local width=0
			local primitive=if kind then table.find(types,kind) else nil
			local operation=if primitive then ops[primitive] else "bits"
			if primitive then width=bits[primitive]
			elseif kind=="bitpack" then
				local _,ending,count=string.find(line,"^%s*%(%s*(%d+)%s*%)",(last::number)+1)
				width=tonumber(count) or 0
				if ending then last=ending;typeEnd=first+ending-1 end
			end
			local _,fieldEnd,name=string.find(line,"^%s*([A-Za-z_][A-Za-z0-9_]*)",(last or #line)+1)
			local message:string?=nil
			if not primitive and kind~="bitpack" then message="Unknown ABI type: "..(kind or "?")
			elseif width<1 or width>64 or operation=="bits" and width>32 then message="bitpack width must be 1..32"
			elseif not name then message="Expected a field name"
			elseif table.find(names,name) then message="Duplicate field: "..name end
			local value=0
			if not message and fieldEnd then
				local suffix=string.sub(line,fieldEnd+1)
				if string.find(suffix,"%S") then
					local literal=string.match(suffix,"^%s*=%s*(.-)%s*$")
					local number=if literal then Number(literal,operation,width) else nil
					if number==nil then message="Invalid default value for "..tostring(name or "field") else value=number end
				end
			end
			if message then table.insert(errors,{typeStart,typeEnd,Enum.Severity.Error,message})
			else
				if primitive then cursor=math.ceil(cursor/8)*8 end
				table.insert(names,name::string);table.insert(operations,operation)
				table.insert(offsets,cursor);table.insert(widths,width);table.insert(defaults,value)
				cursor+=width
			end
		end
		first=finish+1
	end
	if #names==0 and #errors==0 then table.insert(errors,{opening,opening,Enum.Severity.Error,"Struct needs at least one field"}) end
	return math.ceil(cursor/8),names,operations,offsets,widths,defaults,errors
end

local _,_,_,_,_,_,errors=Schema(text)
return errors
]==]

--#def<StructEnv>(value:string?, headers:{[string]:string}, local_headers:{[string]:string}, global_functions:{[string]:unknown}, local_functions:{[string]:unknown}, env:{[string]:unknown})
--[==[
type Lint={number|string|Enum.Severity}
local Number=function(text:string,operation:string,width:number):number?
	local value=tonumber(text)
	if not value or value~=value or math.abs(value)==math.huge then return nil end
	if operation=="f64" then return value end
	if operation=="f32" then return if math.abs(value)<=3.4028234663852886e38 then value else nil end
	local signed=string.sub(operation,1,1)=="i"
	local minimum=if signed then -2^(width-1) else 0
	local maximum=if signed then 2^(width-1)-1 else 2^width-1
	return if value%1==0 and value>=minimum and value<=maximum then value else nil
end
local Schema=function(text:string):(number,{string},{string},{number},{number},{number},{Lint})
	local names={}::{string}
	local operations={}::{string}
	local offsets={}::{number}
	local widths={}::{number}
	local defaults={}::{number}
	local errors={}::{Lint}
	local _,opening=string.find(text,"^%s*struct%s*{")
	local closing=if opening then string.find(text,"}%s*$",opening+1) else nil
	if not opening or not closing then return 0,names,operations,offsets,widths,defaults,{{1,#text,Enum.Severity.Error,"Expected struct { ... }"}} end
	local types={"U8","I8","U16","I16","U32","I32","F32","F64"}
	local bits={8,8,16,16,32,32,32,64}
	local ops={"u8","i8","u16","i16","u32","i32","f32","f64"}
	local cursor=0
	local first=opening+1
	while first<closing do
		local finish=math.min(string.find(text,"\n",first,true) or closing,closing)
		local line=string.sub(text,first,finish-1)
		local comment=string.find(line,"--",1,true)
		if comment then line=string.sub(line,1,comment-1) end
		if string.find(line,"%S") then
			local _,last,kind=string.find(line,"^%s*([A-Za-z_][A-Za-z0-9_]*)")
			local typeStart=first+(string.find(line,"%S") or 1)-1
			local typeEnd=first+(last or #line)-1
			local width=0
			local primitive=if kind then table.find(types,kind) else nil
			local operation=if primitive then ops[primitive] else "bits"
			if primitive then width=bits[primitive]
			elseif kind=="bitpack" then
				local _,ending,count=string.find(line,"^%s*%(%s*(%d+)%s*%)",(last::number)+1)
				width=tonumber(count) or 0
				if ending then last=ending;typeEnd=first+ending-1 end
			end
			local _,fieldEnd,name=string.find(line,"^%s*([A-Za-z_][A-Za-z0-9_]*)",(last or #line)+1)
			local message:string?=nil
			if not primitive and kind~="bitpack" then message="Unknown ABI type: "..(kind or "?")
			elseif width<1 or width>64 or operation=="bits" and width>32 then message="bitpack width must be 1..32"
			elseif not name then message="Expected a field name"
			elseif table.find(names,name) then message="Duplicate field: "..name end
			local value=0
			if not message and fieldEnd then
				local suffix=string.sub(line,fieldEnd+1)
				if string.find(suffix,"%S") then
					local literal=string.match(suffix,"^%s*=%s*(.-)%s*$")
					local number=if literal then Number(literal,operation,width) else nil
					if number==nil then message="Invalid default value for "..tostring(name or "field") else value=number end
				end
			end
			if message then table.insert(errors,{typeStart,typeEnd,Enum.Severity.Error,message})
			else
				if primitive then cursor=math.ceil(cursor/8)*8 end
				table.insert(names,name::string);table.insert(operations,operation)
				table.insert(offsets,cursor);table.insert(widths,width);table.insert(defaults,value)
				cursor+=width
			end
		end
		first=finish+1
	end
	if #names==0 and #errors==0 then table.insert(errors,{opening,opening,Enum.Severity.Error,"Struct needs at least one field"}) end
	return math.ceil(cursor/8),names,operations,offsets,widths,defaults,errors
end

value=value or ""
local errors={}::{Lint}
local output={}::{string}
local declared={}::{[string]:string}
local activeName,activeType="",""
local activeSize,blockErrors=0,0
local names,operations={}::{string},{}::{string}
local offsets,widths,values={}::{number},{}::{number},{}::{number}
local assigned={}::{[number]:boolean}
local Error=function(first:number,last:number,message:string):()
	table.insert(errors,{first,last,Enum.Severity.Error,message})
end
local Write=function(variable:string,operation:string,offset:number,width:number,value:number):string
	return "buffer.write"..operation.."("..variable..","..(if operation=="bits" then offset..","..width else tostring(offset//8))..","..string.format("%.17g",value)..")"
end
local first=1
while first<=#value do
	local finish=string.find(value,"\n",first,true) or #value+1
	local line=string.sub(value,first,finish-1)
	local comment=string.find(line,"--",1,true)
	if comment then line=string.sub(line,1,comment-1) end
	local start=first+(string.find(line,"%S") or 1)-1
	local last=first+#line-1
	if not string.find(line,"%S") then first=finish+1;continue end
	if activeName~="" then
		if string.find(line,"^%s*}%s*$") then
			if #errors==blockErrors then
				table.insert(output,"local "..activeName.."=buffer.create("..activeSize..")")
				for i,number in values do if number~=0 then table.insert(output,Write(activeName,operations[i],offsets[i],widths[i],number)) end end
				declared[activeName]=activeType
			end
			activeName=""
		elseif #names>0 then
			local field,literal=string.match(line,"^%s*([A-Za-z_][A-Za-z0-9_]*)%s*=%s*(.-)%s*$")
			local index=if field then table.find(names,field) else nil
			if not field then Error(start,last,"Expected Field = number")
			elseif not index then Error(start,start+#field-1,"Unknown field: "..activeType.."."..field)
			elseif assigned[index] then Error(start,start+#field-1,"Duplicate initializer: "..field)
			else
				local number=Number(literal or "",operations[index],widths[index])
				if number==nil then Error(start,last,"Value is out of range or not a valid number")
				else values[index]=number;assigned[index]=true end
			end
		end
	else
		local pretendKind,pretendName=string.match(line,"^%s*pretend%s+struct%s+([A-Za-z_][A-Za-z0-9_]*)%s+([A-Za-z_][A-Za-z0-9_]*)%s*$")
		local kind,name=string.match(line,"^%s*struct%s+([A-Za-z_][A-Za-z0-9_]*)%s+([A-Za-z_][A-Za-z0-9_]*)%s*{%s*$")
		if pretendKind and pretendName then
			local source=local_headers["structs_"..pretendKind] or headers["structs_"..pretendKind]
			if declared[pretendName]~=nil or env[pretendName]~=nil then Error(start,last,"Variable already declared: "..pretendName)
			elseif not source then Error(start,last,"Unknown struct type: "..pretendKind)
			else
				local _,_,_,_,_,_,problems=Schema(source)
				if #problems>0 then Error(start,last,pretendKind..": "..tostring(problems[1][4]))
				else declared[pretendName]=pretendKind end
			end
		elseif kind and name then
			activeName=name;activeType=kind;blockErrors=#errors;assigned={}
			names={};operations={};offsets={};widths={};values={}
			local source=local_headers["structs_"..kind] or headers["structs_"..kind]
			if declared[name]~=nil or env[name]~=nil then Error(start,last,"Variable already declared: "..name) end
			if not source then Error(start,last,"Unknown struct type: "..kind)
			else
				local problems
				activeSize,names,operations,offsets,widths,values,problems=Schema(source)
				for _,problem in problems do Error(start,last,kind..": "..tostring(problem[4])) end
			end
		else
			local variable,field,literal=string.match(line,"^%s*([A-Za-z_][A-Za-z0-9_]*)%.([A-Za-z_][A-Za-z0-9_]*)%s*=%s*(.-)%s*$")
			if not variable or not field or not literal then Error(start,last,"Expected struct Type Buffer { ... } or Buffer.Field = number")
			else
				local structType=declared[variable] or env[variable]
				if type(structType)~="string" then Error(start,start+#variable-1,"Unknown struct variable: "..variable)
				else
					local source=local_headers["structs_"..structType] or headers["structs_"..structType]
					if not source then Error(start,last,"Unknown struct type: "..structType)
					else
						local _,fields,ops,bits,sizes,_,problems=Schema(source)
						local index=table.find(fields,field)
						if #problems>0 then Error(start,last,structType..": "..tostring(problems[1][4]))
						elseif not index then Error(start+#variable+1,start+#variable+#field,"Unknown field: "..structType.."."..field)
						else
							local number=Number(literal,ops[index],sizes[index])
							if number==nil then Error(start,last,"Value is out of range or not a valid number")
							else table.insert(output,Write(variable,ops[index],bits[index],sizes[index],number)) end
						end
					end
				end
			end
		end
	end
	first=finish+1
end
if activeName~="" then Error(#value+1,#value,"Expected } to close "..activeName) end
local generated:string?=nil
local diagnostics:{Lint}?=errors
if #errors==0 then
	for name,kind in declared do env[name]=kind end
	generated=table.concat(output,"\n");diagnostics=nil
end
return generated,diagnostics
]==]

--#header<structs_Cool>&<StructTypes>::<StructABI>
--[[
struct {
	U32 X
	U32 Y
	U32 Z
}
]]

--[[#func<StructEnv>(
struct Cool MyStruct {
	X = 1
	Y = 4
	Z = 67
}
)]]local MyStruct=buffer.create(12)
buffer.writeu32(MyStruct,0,1)
buffer.writeu32(MyStruct,4,4)
buffer.writeu32(MyStruct,8,67)--[[\func]]

if buffer.readu32(MyStruct,0)~=1 or buffer.readu32(MyStruct,4)~=4 or buffer.readu32(MyStruct,8)~=67 then error("Initialization failed") end

--[[#func<StructEnv>(
MyStruct.X = 99
MyStruct.Y = 99
MyStruct.Z = 99
)]]buffer.writeu32(MyStruct,0,99)
buffer.writeu32(MyStruct,4,99)
buffer.writeu32(MyStruct,8,99)--[[\func]]

if buffer.len(MyStruct)~=12 or buffer.readu32(MyStruct,0)~=99 or buffer.readu32(MyStruct,4)~=99 or buffer.readu32(MyStruct,8)~=99 then error("Field assignment failed") end
print("[StructEnv] PASS | MyStruct is a 12-byte buffer | X=99 Y=99 Z=99")
local StructVariable=buffer.create(12)
--[[#func<StructEnv>(
pretend struct Cool StructVariable
StructVariable.X = 123
)]]buffer.writeu32(StructVariable,0,123)--[[\func]]
if buffer.readu32(StructVariable,0)~=123 then error("Pretend declaration failed") end
return MyStruct
