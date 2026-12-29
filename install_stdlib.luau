--!strict
--!optimize 2
--#Include Standard Library installer,for installs made before the library was bundled.
--Paste into the Studio command bar with the #Include plugin enabled.Entries with these names are replaced
--by the bundled ones;nothing else in your library and no setting changes.

local Include=(_G::any).Include
if not Include then error("Include is not ready:enable the #Include plugin,then run this again",0) end

local added,updated,same=0,0,0
local install=function(get:string,register:string,name:string,source:string):()
	local old:string?=Include[get](name)
	if old==source then same+=1 return end
	Include[register](name,source)
	if old then updated+=1 print("[stdlib] replaced "..name.." ("..register..")") else added+=1 end
end

--Header IncludeAPI
install("GetHeader","RegisterHeader","IncludeAPI",[=[
local __Include:{RegisterHeader:(name:string,source:string)->();RegisterMacroFunction:(name:string,source:string)->();RegisterAutoCompleter:(name:string,source:string)->();RegisterLinter:(name:string,source:string)->();GetHeader:(name:string)->string?;GetMacroFunction:(name:string)->string?;GetAutoCompleter:(name:string)->string?;GetLinter:(name:string)->string?;ListHeaders:()->{string};ListMacroFunctions:()->{string};ListAutoCompleters:()->{string};ListLinters:()->{string};DeleteHeader:(name:string)->boolean;DeleteMacroFunction:(name:string)->boolean;DeleteAutoCompleter:(name:string)->boolean;DeleteLinter:(name:string)->boolean;Update:(script:LuaSourceContainer)->boolean;UpdateAll:()->(number,number);UpdatePath:()->(number,number);SetPath:(path:string)->boolean;Load:((data:string|LuaSourceContainer)->boolean)&((data:string|LuaSourceContainer,merge:boolean,skipConflicts:boolean?)->boolean);ExportBinary:(selectEditor:boolean?)->string;ExportJSON:(selectEditor:boolean?)->string;yshd_to_json:(data:string)->string;json_to_yshd:(data:string)->string;Save:()->();PromptEraseData:()->()}=_G.Include;if not __Include then local T:{thread}=_G.IncludeWait;if not T then T={};_G.IncludeWait=T end;table.insert(T,coroutine.running());coroutine.yield();__Include=_G.Include::typeof(__Include) end]=])

--Macro struct
install("GetMacroFunction","RegisterMacroFunction","struct",[=[
--!strict
--!optimize 2
type Field={name:string,kind:string,nocast:boolean,optional:boolean,index:number,first:number,last:number}
type Struct={fields:{Field},byName:{[string]:Field}}
type Token={kind:string,text:string,first:number,last:number,line:number}

--Each line is "Type Name" or "[n] Type Name".[n] claims that key whatever the order;the others take the
--free keys from 1 in the order written."NOCAST" in front means no cast is added for that field.
--"?" in front means a { } may leave the field out,whatever its type.
--Returns the struct and lint rows.
local parseStruct=function(text:string):(Struct,{any})
	local struct:Struct={fields={},byName={}}
	local rows:{any}={}
	local claimed:{[number]:Field}={}
	local ordered:{Field}={}
	local position:number=1
	while position<=#text do
		local newline:number=string.find(text,"\n",position,true) or #text+1
		local line:string=string.sub(text,position,newline-1)
		local body:string=string.gsub(string.gsub(line,"%-%-.*$",""),"%s+$","")
		local lead:number=#(string.match(body,"^%s*") or "")
		local first:number,last:number=position+lead,position+#body-1
		position=newline+1
		body=string.sub(body,lead+1)
		if body=="" then continue end
		--The tags NOCAST and ? and the claim [n] may come in any order.
		local typed:string=body
		local claim:string?=nil
		local nocast:boolean,optional:boolean=false,false
		while true do
			local uncast:string?=string.match(typed,"^NOCAST%s+(.*)$")
			if uncast then nocast,typed=true,uncast continue end
			local loose:string?=string.match(typed,"^%?%s*(.*)$")
			if loose then optional,typed=true,loose continue end
			local number:string?,rest:string=string.match(typed,"^%[(%d+)%]%s*(.*)$")
			if number and not claim then claim,typed=number,rest continue end
			break
		end
		local kind:string?,name:string?=string.match(typed,"^(.-)%s+([%a_][%w_]*)$")
		if not kind or not name or kind=="" then
			table.insert(rows,{first,last,Enum.Severity.Error,"Write a field as: Type Name, or [n] Type Name"})
			continue
		end
		if struct.byName[name] then
			table.insert(rows,{first,last,Enum.Severity.Error,"Field "..name.." is declared twice"})
			continue
		end
		local field:Field={name=name,kind=kind,nocast=nocast,optional=optional,index=0,first=first,last=last}
		struct.byName[name]=field
		table.insert(struct.fields,field)
		local wanted:number?=tonumber(claim)
		if wanted and wanted<1 then
			table.insert(rows,{first,last,Enum.Severity.Error,"Keys start at 1"})
			table.insert(ordered,field)
		elseif wanted and claimed[wanted] then
			table.insert(rows,{first,last,Enum.Severity.Warning,"["..wanted.."] is already claimed by "..claimed[wanted].name})
			table.insert(ordered,field)
		elseif wanted then
			field.index=wanted
			claimed[wanted]=field
		else
			table.insert(ordered,field)
		end
	end
	local free:number=1
	for _,field in ordered do
		while claimed[free] do free+=1 end
		field.index=free
		claimed[free]=field
	end
	return struct,rows
end

local SYMBOLS:{string}={"...","..=","//=","::","==","~=","<=",">=","..","//","+=","-=","*=","/=","%=","^=","->"}
--Comments are tokens,so a field anchor can be found;blanks are not.
local lex=function(text:string):{Token}
	local tokens:{Token}={}
	local position:number,line:number=1,1
	local longEnd=function(open:number):number?
		local level:string?=string.match(text,"^%[(=*)%[",open)
		if not level then return nil end
		local _,finish=string.find(text,"]"..level.."]",open+#level+2,true)
		return finish or #text
	end
	--One brace depth for every interpolation that is open.
	local braces:{number}={}
	while position<=#text do
		local char:string=string.sub(text,position,position)
		if string.match(char,"%s") then
			if char=="\n" then line+=1 end
			position+=1
			continue
		end
		local kind:string,last:number="symbol",position
		if string.sub(text,position,position+1)=="--" then
			kind="comment"
			last=longEnd(position+2) or ((string.find(text,"\n",position,true) or #text+1)-1)
		elseif char=="`" or char=="}" and braces[#braces]==0 then
			--The text between expressions.What follows one is a "chunk",so it never reads as a call argument.
			if char=="}" then kind="chunk";table.remove(braces) else kind="string" end
			local scan:number=position+1
			while scan<=#text do
				local found:string=string.sub(text,scan,scan)
				if found=="\\" then
					scan=if string.sub(text,scan+1,scan+2)=="u{" then (string.find(text,"}",scan+3,true) or #text)+1 else scan+2
					continue
				end
				if found=="{" then table.insert(braces,0) break end
				if found=="`" then break end
				scan+=1
			end
			last=math.min(scan,#text)
		elseif char=="\"" or char=="'" then
			kind="string"
			local scan:number=position+1
			while scan<=#text do
				local found:string=string.sub(text,scan,scan)
				if found=="\\" then scan+=2 continue end
				if found==char or found=="\n" then break end
				scan+=1
			end
			last=math.min(scan,#text)
		elseif char=="[" and longEnd(position) then
			kind="string"
			last=longEnd(position)::number
		elseif string.match(char,"[%a_]") then
			kind="name"
			local _,finish=string.find(text,"^[%w_]+",position)
			last=finish::number
		elseif string.match(char,"%d") or char=="." and string.match(text,"^%.%d",position) then
			kind="number"
			local _,finish=string.find(text,"^[%w_%.]+",position)
			last=finish::number
		else
			if braces[#braces] then
				if char=="{" then braces[#braces]+=1 elseif char=="}" then braces[#braces]-=1 end
			end
			for _,symbol in SYMBOLS do
				if string.sub(text,position,position+#symbol-1)==symbol then last=position+#symbol-1 break end
			end
		end
		local word:string=string.sub(text,position,last)
		table.insert(tokens,{kind=kind,text=word,first=position,last=last,line=line})
		for _ in string.gmatch(word,"\n") do line+=1 end
		position=last+1
	end
	return tokens
end

local anchorName=function(token:Token?):string?
	return if token and token.kind=="comment" then string.match(token.text,"^%-%-%[%[%s*([%a_][%w_]*)%s*%]%]$") else nil
end
local nextCode=function(tokens:{Token},index:number):number
	index+=1
	while tokens[index] and tokens[index].kind=="comment" do index+=1 end
	return index
end
--An "if" after one of these is an expression,which has no "end".
local BEFORE_EXPRESSION:{[string]:boolean}={["="]=true,["("]=true,[","]=true,["{"]=true,["["]=true,["return"]=true,["and"]=true,["or"]=true,["not"]=true,[".."]=true,["+"]=true,["-"]=true,["*"]=true,["/"]=true,["=="]=true,["~="]=true,["<"]=true,[">"]=true,["<="]=true,[">="]=true}
--The first token of each entry of the constructor opened at open,and where it closes if it does.
local entries=function(tokens:{Token},open:number):({number},number?)
	local starts:{number}={}
	local depth:number,blocks:number=1,0
	local previous:string,fresh:boolean="{",true
	local index:number=nextCode(tokens,open)
	while tokens[index] do
		local word:string=tokens[index].text
		if fresh and word~="}" then table.insert(starts,index) end
		fresh=false
		if word=="function" then blocks+=1
		elseif blocks>0 and (word=="do" or word=="if" and not BEFORE_EXPRESSION[previous]) then blocks+=1
		elseif blocks>0 and word=="end" then blocks-=1
		elseif word=="{" or word=="(" or word=="[" then depth+=1
		elseif word=="}" or word==")" or word=="]" then
			depth-=1
			if depth==0 then return starts,index end
		elseif (word=="," or word==";") and depth==1 and blocks==0 then fresh=true end
		previous=word
		index=nextCode(tokens,index)
	end
	return starts,nil
end
--The "{" given to the variable named at index on its own line,if any.
local constructorAt=function(tokens:{Token},index:number):number?
	local scan:number=index+1
	while tokens[scan] and tokens[scan].line==tokens[index].line do
		if tokens[scan].text=="=" then
			local open:number=nextCode(tokens,scan)
			return if tokens[open] and tokens[open].text=="{" then open else nil
		end
		scan+=1
	end
	return nil
end
local findHeader=function(name:string,first:{[string]:string}?,second:{[string]:string}?):string?
	local wanted:string=string.lower(name.."_struct")
	for _,set in {first or {},second or {}} do
		for key,text in set do
			if string.lower(key)==wanted then return text end
		end
	end
	return nil
end
local STATEMENT_WORDS:{[string]:boolean}={["do"]=true,["then"]=true,["else"]=true,["repeat"]=true,[";"]=true}
local OPERATOR_WORDS:{[string]:boolean}={["and"]=true,["or"]=true,["not"]=true,["return"]=true,["local"]=true,["if"]=true,["while"]=true,["until"]=true,["elseif"]=true,["in"]=true}
local WRITES:{[string]:boolean}={["="]=true,["+="]=true,["-="]=true,["*="]=true,["/="]=true,["//="]=true,["%="]=true,["^="]=true,["..="]=true}
local CLOSERS:{[string]:string}={["("]=")",["["]="]",["{"]="}",["<"]=">"}

return function(value:string?,headers:{[string]:string},local_headers:{[string]:string},global_functions:any,local_functions:any,env:any,returns:boolean):(string?,{any}?)
	if not value then return nil end
	local rows:{any}={}
	local tokens:{Token}=lex(value)
	local parsed:{[string]:Struct|boolean}={}
	local fieldAt=function(struct:Struct,key:number):Field?
		for _,field in struct.fields do
			if field.index==key then return field end
		end
		return nil
	end
	local structOf=function(name:string):Struct?
		local known=parsed[name]
		if known==nil then
			local text:string?=findHeader(name,local_headers,headers)
			known=if text then (parseStruct(text)) else false
			parsed[name]=known
		end
		return if known then known::Struct else nil
	end
	--The next or previous token that is not a comment.
	local step=function(index:number,direction:number):number
		index+=direction
		while tokens[index] and tokens[index].kind=="comment" do index+=direction end
		return index
	end
	local word=function(index:number):string
		return if tokens[index] then tokens[index].text else ""
	end
	--Past a balanced pair starting at index,or index when there is none.
	local skipPair=function(index:number):number
		local open:string=word(index)
		local close:string=CLOSERS[open]
		local depth:number=0
		while tokens[index] do
			if word(index)==open then depth+=1
			elseif word(index)==close then
				depth-=1
				if depth==0 then return step(index,1) end
			end
			index=step(index,1)
		end
		return index
	end
	--The token after the type written after "::".
	local skipType:(number)->number
	skipType=function(index:number):number
		while true do
			if word(index)=="(" then
				index=skipPair(index)
				if word(index)=="->" then return skipType(step(index,1)) end
			elseif word(index)=="{" then
				index=skipPair(index)
			elseif word(index)=="typeof" then
				index=skipPair(step(index,1))
			elseif tokens[index] and tokens[index].kind~="comment" then
				local name:Token=tokens[index]
				index=step(index,1)
				while word(index)=="." do index=step(step(index,1),1) end
				if word(index)=="<" and tokens[index].first==tokens[index-1].last+1 and name.kind=="name" then index=skipPair(index) end
			end
			while word(index)=="?" do index=step(index,1) end
			if word(index)~="|" and word(index)~="&" then return index end
			index=step(index,1)
		end
	end
	local startsStatement=function(index:number):boolean
		local before:number=step(index,-1)
		local token:Token?=tokens[before]
		if not token or STATEMENT_WORDS[token.text] then return true end
		--Right after the "{" of an interpolation is an expression.
		if (token.kind=="string" or token.kind=="chunk") and string.sub(token.text,-1)=="{" then return false end
		if token.line==tokens[index].line or OPERATOR_WORDS[token.text] then return false end
		return token.kind~="symbol" or token.text==")" or token.text=="]" or token.text=="}"
	end
	--Whether the expression from index to the token at after is assigned to,alone or in a list.
	local assigned=function(index:number,after:number):boolean
		if WRITES[word(after)] then return true end
		if word(after)~="," then return false end
		local scan:number=after
		while word(scan)=="," do
			scan=step(scan,1)
			if not tokens[scan] or tokens[scan].kind~="name" then return false end
			scan=step(scan,1)
			while word(scan)=="." or word(scan)=="[" do
				scan=if word(scan)=="." then step(step(scan,1),1) else skipPair(scan)
			end
		end
		if word(scan)~="=" then return false end
		--The list must begin its statement,or these are arguments.
		local back:number=index
		while word(step(back,-1))=="," do
			back=step(step(back,-1),-1)
			while word(back)=="]" or word(step(back,-1))=="." do back=step(step(back,-1),-1) end
		end
		return startsStatement(back)
	end

	local bound:{[string]:string}={}
	local edits:{{first:number,last:number,text:string}}={}
	--Name= and --[[Name]][n]= inside a struct's constructor take the field's current key.
	local construct=function(open:number,structName:string):()
		local struct:Struct?=structOf(structName)
		if not struct then return end
		local used:{[string]:boolean}={}
		--Keys filled by number,and whether something may fill keys this cannot see.
		local keys:{[number]:boolean}={}
		local positional:number,unknown:boolean=0,false
		local starts,closed=entries(tokens,open)
		for entry,at in starts do
			local token:Token=tokens[at]
			local anchor:string?=anchorName(tokens[at-1])
			local fieldName:string,nameToken:Token,first:number,last:number
			local marked:boolean=false
			if token.text=="[" and anchor and tokens[at+1] and tokens[at+1].kind=="number" and word(at+2)=="]" then
				fieldName,nameToken,first,last,marked=anchor,tokens[at-1],token.first,tokens[at+2].last,true
			elseif token.kind=="name" and word(step(at,1))=="=" then
				fieldName,nameToken,first,last=token.text,token,token.first,token.last
			elseif token.text=="[" and tokens[at+1] and tokens[at+1].kind=="number" and word(at+2)=="]" and word(step(at+2,1))=="="
				and fieldAt(struct,tonumber(word(at+1)) or 0) then
				local field:Field=fieldAt(struct,tonumber(word(at+1)) or 0)::Field
				fieldName,nameToken,first,last=field.name,tokens[at+1],token.first,tokens[at+2].last
			else
				if token.text=="[" then
					local key:Token?=tokens[at+1]
					if key and key.kind=="number" and word(at+2)=="]" then
						keys[tonumber(key.text) or 0]=true
						table.insert(rows,{key.first,key.last,Enum.Severity.Error,structName.."_struct has no field at ["..key.text.."]"})
					elseif not key or key.kind~="string" then unknown=true end
				else
					positional+=1
					keys[positional]=true
					--A call or "..." at the end can fill several keys.
					if closed and entry==#starts then
						local last:number=step(closed,-1)
						if word(last)=="," or word(last)==";" then last=step(last,-1) end
						if word(last)==")" or word(last)=="..." then unknown=true end
					end
				end
				continue
			end
			local field:Field?=struct.byName[fieldName]
			if not field then
				table.insert(rows,{nameToken.first,nameToken.last,Enum.Severity.Error,structName.."_struct has no field "..fieldName})
				continue
			end
			if used[fieldName] then
				table.insert(rows,{nameToken.first,nameToken.last,Enum.Severity.Warning,fieldName.." is set twice"})
			end
			used[fieldName]=true
			local text:string=(if marked then "" else "--[["..fieldName.."]]").."["..field.index.."]"
			if text~=string.sub(value,first,last) then
				table.insert(edits,{first=first,last=last,text=text})
				if not returns then
					table.insert(rows,{nameToken.first,nameToken.last,Enum.Severity.Warning,"Sync to update "..fieldName})
				end
			end
		end
		--A constructor still being written is left alone.
		if not closed or unknown then return end
		local missing:{string}={}
		for _,field in struct.fields do
			if not field.optional and not used[field.name] and not keys[field.index] then table.insert(missing,field.name) end
		end
		if #missing>0 then
			local message:string=structName.."_struct is missing "..table.concat(missing,",")
			for _,brace in {tokens[open],tokens[closed]} do
				table.insert(rows,{brace.first,brace.last,Enum.Severity.Error,message})
			end
		end
	end
	local index:number=1
	while tokens[index] do
		local token:Token=tokens[index]
		local current:number=index
		index+=1
		if token.kind~="name" then continue end
		local previous:string=word(step(current,-1))
		if previous=="." or previous==":" then continue end
		local anchor:string?=anchorName(tokens[current+1])
		if anchor and (previous=="local" or word(step(current,1))==":") then
			bound[token.text]=anchor
			if not structOf(anchor) then
				table.insert(rows,{tokens[current+1].first,tokens[current+1].last,Enum.Severity.Error,"No header "..anchor.."_struct"})
			end
			local open:number?=constructorAt(tokens,current)
			if open then construct(open,anchor) end
			continue
		end
		if previous=="local" then bound[token.text]=nil continue end
		local structName:string?=bound[token.text]
		if not structName then continue end
		if not anchor and word(step(current,1))=="=" then
			local open:number?=constructorAt(tokens,current)
			if open then construct(open,structName) end
			continue
		end
		local struct:Struct?=structOf(structName)
		if not struct then continue end

		local fieldName:string,nameToken:Token,after:number
		local written:number=0
		if anchor then
			--Already expanded:Var--[[Field]][n]::Type
			local open:number=step(current,1)
			if word(open)~="[" or not tokens[open+1] or tokens[open+1].kind~="number" or word(open+2)~="]" then continue end
			fieldName,nameToken=anchor,tokens[current+1]
			written=tonumber(word(open+1)) or 0
			after=step(open+2,1)
			if word(after)=="::" then
				local past:number=skipType(step(after,1))
				local known:Field?=struct.byName[fieldName]
				--A cast you wrote on a NOCAST field stays,unless the field is assigned to.
				if not (known and known.nocast) or assigned(current,past) then after=past end
			end
		elseif word(current+1)=="[" and tokens[current+2] and tokens[current+2].kind=="number" and word(current+3)=="]" then
			--A key typed by hand takes the name it has now.
			local key:Token=tokens[current+2]
			local typed:Field?=fieldAt(struct,tonumber(key.text) or 0)
			if not typed then
				table.insert(rows,{key.first,key.last,Enum.Severity.Error,structName.."_struct has no field at ["..key.text.."]"})
				continue
			end
			fieldName,nameToken=typed.name,key
			after=step(current+3,1)
			if word(after)=="::" then
				local past:number=skipType(step(after,1))
				if not typed.nocast or assigned(current,past) then after=past end
			end
		elseif word(current+1)=="." and tokens[current+2] and tokens[current+2].kind=="name" then
			fieldName,nameToken=word(current+2),tokens[current+2]
			after=step(current+2,1)
		else
			continue
		end
		local field:Field?=struct.byName[fieldName]
		if not field then
			table.insert(rows,{nameToken.first,nameToken.last,Enum.Severity.Error,structName.."_struct has no field "..fieldName})
			continue
		end

		--Our own parentheses from an earlier pass are rebuilt,not nested.
		local first:number,last:number=token.first,tokens[step(after,-1)].last
		--Only a pair with no comment inside can be one of ours.
		if word(current-1)=="(" and step(after,-1)==after-1 and anchor and word(after)==")" then
			local beyond:string=word(step(after,1))
			if beyond=="." or beyond=="[" or beyond==":" or beyond=="(" or beyond=="<" or beyond=="<=" then
				current=step(current,-1)
				first,last=tokens[current].first,tokens[after].last
				after=step(after,1)
			end
		end
		local following:string=word(after)
		local suffix:boolean=following=="." or following=="[" or following==":" or following=="(" or following=="{"
			or following=="<" or following=="<=" or tokens[after]~=nil and tokens[after].kind=="string"
		local cast:string=if field.nocast then "" else "::"..field.kind
		local text:string=token.text.."--[["..field.name.."]]["..field.index.."]"
		if assigned(current,after) then
			--Luau cannot cast what it assigns to.
		elseif cast~="" and suffix then
			if not startsStatement(current) then text="("..text..cast..")" end
		else
			text..=cast
		end
		if text~=string.sub(value,first,last) then
			table.insert(edits,{first=first,last=last,text=text})
			if not returns then
				table.insert(rows,{nameToken.first,nameToken.last,Enum.Severity.Warning,
					if written~=0 and written~=field.index then fieldName.." moved to ["..field.index.."]:Sync"
					elseif anchor and cast~="" and text==string.sub(value,first,last)..cast then "Sync to add "..cast.." to "..fieldName
					else "Sync to update "..fieldName})
			end
		end
		index=after
	end

	--Tags are by name,not by scope,so a tagged name must not be declared again.Lint only.
	local declared:{number}={}
	for at,token in tokens do
		if token.text=="for" or token.text=="local" and word(step(at,1))~="function" then
			local name:number=step(at,1)
			while tokens[name] and tokens[name].kind=="name" do
				table.insert(declared,name)
				local after:number=step(name,1)
				if word(after)==":" then after=skipType(step(after,1)) end
				if word(after)~="," then break end
				name=step(after,1)
			end
		elseif token.text=="function" then
			local scan:number=step(at,1)
			if word(step(at,-1))=="local" then table.insert(declared,scan) end
			while tokens[scan] and word(scan)~="(" do
				scan=if word(scan)=="<" then skipPair(scan) else step(scan,1)
			end
			scan=step(scan,1)
			while tokens[scan] and word(scan)~=")" do
				if tokens[scan].kind=="name" then table.insert(declared,scan) end
				scan=step(scan,1)
				if word(scan)==":" then scan=skipType(step(scan,1)) end
				if word(scan)=="," then scan=step(scan,1) end
			end
		end
	end
	local tagged:{[string]:string}={}
	for _,at in declared do
		tagged[word(at)]=tagged[word(at)] or anchorName(tokens[at+1])
	end
	for _,at in declared do
		local structName:string?=tagged[word(at)]
		if structName and anchorName(tokens[at+1])~=structName then
			table.insert(rows,{tokens[at].first,tokens[at].last,Enum.Severity.Error,
				word(at).." is tagged "..structName.."_struct in this region:use another name"})
		end
	end

	local lint:{any}?=if #rows>0 then rows else nil
	if not returns then return nil,lint end
	--Returning nil would erase the region,so the text always comes back.
	table.sort(edits,function(a,b):boolean return a.first<b.first end)
	local result:string=value
	for position=#edits,1,-1 do
		local edit=edits[position]
		result=string.sub(result,1,edit.first-1)..edit.text..string.sub(result,edit.last+1)
	end
	return result,lint
end
]=])

--Macro Combine
install("GetMacroFunction","RegisterMacroFunction","Combine",[==[
--!strict
--!optimize 2
type Stage={name:string,args:string?,first:number,last:number,argsFirst:number}

--The close that matches the open at "from",skipping quoted strings.
local matching=function(text:string,from:number,open:string,close:string):number?
	local depth:number,position:number=0,from
	while position<=#text do
		local char:string=string.sub(text,position,position)
		if char=="\"" or char=="'" or char=="`" then
			position+=1
			while position<=#text do
				local inner:string=string.sub(text,position,position)
				if inner=="\\" then position+=1 elseif inner==char then break end
				position+=1
			end
		elseif char==open then
			depth+=1
		elseif char==close and not (close==">" and string.sub(text,position-1,position-1)=="-") then
			depth-=1
			if depth==0 then return position end
		end
		position+=1
	end
	return nil
end

--Returns the stages,then the first problem as {first,last,message}.
local parseList=function(text:string):({Stage},{any}?)
	local stages:{Stage}={}
	local position:number=1
	while true do
		position=string.find(text,"[^%s,]",position) or #text+1
		if position>#text then return stages,nil end
		if string.sub(text,position,position)~="<" then return stages,{position,#text,"Expected <Name>"} end
		local close:number?=matching(text,position,"<",">")
		if not close then return stages,{position,#text,"Missing >"} end
		local stage:Stage={name=string.sub(text,position+1,close-1),args=nil,first=position,last=close,argsFirst=close+1}
		position=string.find(text,"%S",close+1) or #text+1
		if string.sub(text,position,position)=="(" then
			local finish:number?=matching(text,position,"(",")")
			stage.argsFirst=position+1
			--An unfinished list still completes inside its parentheses.
			stage.args=string.sub(text,position+1,(finish or #text+1)-1)
			table.insert(stages,stage)
			if not finish then return stages,{position,#text,"Missing )"} end
			position=finish+1
		else
			table.insert(stages,stage)
		end
		position=string.find(text,"%S",position) or #text+1
		if position<=#text and string.sub(text,position,position)~="," then
			return stages,{position,#text,"Expected , between entries"}
		end
	end
end

--Splits a region or header body that starts with (<a>,<b>) in a long comment of any level,or on a line
--as --(<a>,<b>) or bare.
--Returns what comes before it,the list without its parentheses,where the list starts,and the rest.
local splitBody=function(text:string):(string?,string,number,string)
	local start:number=string.find(text,"%S") or #text+1
	local level:string?=string.match(text,"^%-%-%[(=*)%[",start)
	if level then
		local open:number=start+#level+4
		local close:number?=string.find(text,"]"..level.."]",open,true)
		if not close then return nil,"",0,text end
		local listed:string?=string.match(string.sub(text,open,close-1),"^%s*%(%s*(<.*)%)%s*$")
		if not listed then return nil,"",0,text end
		return string.sub(text,1,start-1),listed,(string.find(text,"<",open,true)::number),string.sub(text,close+#level+2)
	end
	local newline:number=string.find(text,"\n",start,true) or #text+1
	local line:string=string.gsub(string.sub(text,start,newline-1),"%s+$","")
	local dashes:string=string.match(line,"^%-*%s*") or ""
	local body:string=string.sub(line,#dashes+1)
	local inner:string?=string.match(body,"^%(%s*(<.*)%)$")
	if not inner then return nil,"",0,text end
	local listFirst:number=start+#dashes+(string.find(body,"<",1,true)::number)-1
	return string.sub(text,1,start-1),inner,listFirst,string.sub(text,newline)
end
return function(value:string?,...):(string?,{any}?)
	local headers,local_headers,global_functions,local_functions,env,returns,ast,index,script,arguments=...
	local live:boolean=ast~=nil and buffer.readu8(ast,index)==11
	local rows:{any}={}
	local list:string,listFirst:number,rest:string="",1,""
	--What a region keeps in front of the code,exactly as written.
	local kept:string=""
	if live and arguments then
		list,rest=arguments,value or ""
	elseif live then
		local before:string?,inner:string,at:number,after:string=splitBody(value or "")
		local message:string?=nil
		if not before then message="Write the list after <Combine>:--[=[(<a>,<b>)]=] or --(<a>,<b>)" end
		if message then
			if returns then error(message,0) end
			return nil,{{1,math.max(1,#(value or "")),Enum.Severity.Error,message}}
		end
		list,listFirst,rest=inner,at,after
		--The list is Combine's own:it stays in the file as a comment and no entry sees it.Written on the
		--directive line,Include moves it to the next one,so it has to become a comment there.
		local line:string=string.sub(value::string,#before+1,#(value::string)-#after)
		kept=before..(if string.find(line,"^%-%-") then line else "--"..line)
	elseif value then
		list=value
		--A list wrapped in one pair of parentheses is the same list.
		local inner:string?=string.match(list,"^%s*%(%s*(<.*)%)%s*$")
		if inner then listFirst=string.find(list,"<",1,true)::number;list=inner end
	end
	local stages,problem=parseList(list)
	if problem then
		if returns then error(problem[3],0) end
		table.insert(rows,{listFirst+problem[1]-1,listFirst+problem[2]-1,Enum.Severity.Error,problem[3]})
	end

	local result:string?=if live then rest else nil
	for _,stage in stages do
		local nameFirst:number,nameLast:number=listFirst+stage.first-1,listFirst+stage.last-1
		local run=local_functions and local_functions[stage.name] or global_functions and global_functions[stage.name]
		if not run then
			local message:string="No macro <"..stage.name..">"
			if returns then error(message,0) end
			table.insert(rows,{nameFirst,nameLast,Enum.Severity.Error,message})
			continue
		end
		local own:string?=if stage.args and string.find(stage.args,"%S") then stage.args else nil
		--With nothing before it,a stage sees what it would see on its own:nil or "".
		local input:string?
		if live then input=result else input=own or result or stage.args end
		local success:boolean,output:any,lint:any=pcall(run,input,headers,local_headers,global_functions,local_functions,env,returns,ast,index,script,stage.args)
		if not success then
			if returns then error(output,0) end
			table.insert(rows,{nameFirst,nameLast,Enum.Severity.Error,tostring(output)})
			continue
		end
		if lint then
			--Where the stage's input sits in ours.Generated text has no place,so those rows go on the name.
			local shift:number?=if live then #(value or "")-#rest elseif own then listFirst+stage.argsFirst-2 else nil
			for _,row in lint do
				if shift then
					table.insert(rows,{row[1]+shift,row[2]+shift,row[3],row[4]})
				else
					table.insert(rows,{nameFirst,nameLast,row[3],row[4]})
				end
			end
		end
		--While analysing,every stage lints the text as written.
		if returns and output~=nil then
			result=if not live and own and result then result.."\n"..output else output
		end
	end

	local lint:{any}?=if #rows>0 then rows else nil
	if not returns then return nil,lint end
	if not live then return result,lint end
	local body:string=result or rest
	--Only a line comment needs the break:a long one can share its line with the code.
	if kept~="" and not string.find(kept,"%-%-%[=*%[") and not string.find(body,"^[\r\n]") then body="\n"..body end
	return kept..body,lint
end
]==])

--Macro PublishHeader
install("GetMacroFunction","RegisterMacroFunction","PublishHeader",[=[
--!strict
--!optimize 2
--Names written as A,B or <A>,<B<C>>.
local parseNames=function(text:string):{{any}}
	local names:{{any}}={}
	local position:number=1
	while true do
		position=string.find(text,"[^%s,]",position) or #text+1
		if position>#text then return names end
		if string.sub(text,position,position)=="<" then
			local first:number,last:number?=string.find(text,"%b<>",position)
			if first~=position or not last then
				table.insert(names,{string.sub(text,position),position,#text})
				return names
			end
			table.insert(names,{string.sub(text,position+1,(last::number)-1),position,last})
			position=(last::number)+1
		else
			local last:number=(string.find(text,",",position,true) or #text+1)-1
			table.insert(names,{(string.gsub(string.sub(text,position,last),"%s+$","")),position,last})
			position=last+1
		end
	end
end

local findFolded=function(map:{[string]:string},name:string):string?
	local wanted:string=string.lower(name)
	for key,text in map do
		if string.lower(key)==wanted then return text end
	end
	return nil
end

--Every --#def... in a script,wrapped the way Include wraps a local definition.
return function(value:string?,...):(string?,{any}?)
	local _,local_headers,_,_,_,returns=...
	local Include=(_G::any).Include
	local names=parseNames(value or "")
	local rows:{any}={}
	local changed:{string}={}
	for _,entry in names do
		local name:string,first:number,last:number=entry[1],entry[2],entry[3]
		local source=findFolded(local_headers or {},name)
		local problem:string?=nil
		if not source then
			problem="No local header "..name
		end
		if problem then
			if returns then error(problem,0) end
			table.insert(rows,{first,last,Enum.Severity.Error,problem})
		elseif Include.GetHeader(name)~=source then
			if returns then
				Include.RegisterHeader(name,source)
				table.insert(changed,name)
			else
				table.insert(rows,{first,last,Enum.Severity.Information,"Sync to publish "..name})
			end
		end
	end
	if #changed>0 then
		Include.Save()
		print("[PublishHeader] published "..table.concat(changed,", "))
	end
	return if returns then "" else nil,if #rows>0 then rows else nil
end
]=])

--Macro PublishMacro
install("GetMacroFunction","RegisterMacroFunction","PublishMacro",[=[
--!strict
--!optimize 2
--Names written as A,B or <A>,<B<C>>.
local parseNames=function(text:string):{{any}}
	local names:{{any}}={}
	local position:number=1
	while true do
		position=string.find(text,"[^%s,]",position) or #text+1
		if position>#text then return names end
		if string.sub(text,position,position)=="<" then
			local first:number,last:number?=string.find(text,"%b<>",position)
			if first~=position or not last then
				table.insert(names,{string.sub(text,position),position,#text})
				return names
			end
			table.insert(names,{string.sub(text,position+1,(last::number)-1),position,last})
			position=(last::number)+1
		else
			local last:number=(string.find(text,",",position,true) or #text+1)-1
			table.insert(names,{(string.gsub(string.sub(text,position,last),"%s+$","")),position,last})
			position=last+1
		end
	end
end

local findFolded=function(map:{[string]:string},name:string):string?
	local wanted:string=string.lower(name)
	for key,text in map do
		if string.lower(key)==wanted then return text end
	end
	return nil
end

--Every --#def... in a script,wrapped the way Include wraps a local definition.
local definitions=function(source:string,directives:{[string]:boolean}):{[string]:string}
	local found:{[string]:string}={}
	local position:number=1
	while true do
		local start:number?,finish:number?,word:string?=string.find(source,"%-%-#(def[%a_]*)",position)
		if not start then return found end
		position=(finish::number)+1
		local lineStart:number=start
		while lineStart>1 and string.sub(source,lineStart-1,lineStart-1)~="\n" do lineStart-=1 end
		--Only a directive that opens its line.
		if not directives[word::string] or string.find(string.sub(source,lineStart,start-1),"%S") then continue end
		local open:number,close:number?=string.find(source,"^[ \t]*%b<>",position)
		if not close then continue end
		local name:string=string.sub(source,(string.find(source,"<",open,true)::number)+1,close-1)
		local parameterFirst:number?,parameterLast:number?=string.find(source,"^[ \t]*%b()",close+1)
		if not parameterLast then continue end
		local parameters:string=string.sub(source,(string.find(source,"(",parameterFirst::number,true)::number)+1,parameterLast-1)
		local _,bodyOpen,level=string.find(source,"^%s*%-%-%[(=*)%[",parameterLast+1)
		if not bodyOpen then continue end
		local bodyClose:number?,bodyEnd:number?=string.find(source,"]"..(level::string).."]",bodyOpen+1,true)
		if not bodyClose then continue end
		found[name]="return function("..parameters..")\n"..string.sub(source,bodyOpen+1,bodyClose-1).."\nend"
		position=(bodyEnd::number)+1
	end
end

return function(value:string?,...):(string?,{any}?)
	local _,local_headers,_,_,_,returns,_,_,script=...
	local Include=(_G::any).Include
	local names=parseNames(value or "")
	local rows:{any}={}
	local directives:{[string]:boolean}={def=true,def_func=true}
	local locals:{[string]:string}?=nil
	if script and #names>0 then
		local source=game:GetService("ScriptEditorService"):GetEditorSource(script)
		locals=definitions(source,directives)
	end
	local changed:{string}={}
	for _,entry in names do
		local name:string,first:number,last:number=entry[1],entry[2],entry[3]
		--A local definition first,then a local header holding the module source (--#copy works).
		local source:string?=locals and findFolded(locals,name)
		if source then
			source="--!optimize 2\n"..source
		else
			source=findFolded(local_headers or {},name)
		end
		local problem:string?=nil
		if not source then
			problem="No local macro "..name
		elseif next(directives) then
			local chunk,failure=loadstring(source,name)
			if not chunk then problem=name.." does not compile: "..tostring(failure) end
		end
		if problem then
			if returns then error(problem,0) end
			table.insert(rows,{first,last,Enum.Severity.Error,problem})
		elseif Include.GetMacroFunction(name)~=source then
			if returns then
				Include.RegisterMacroFunction(name,source)
				table.insert(changed,name)
			else
				table.insert(rows,{first,last,Enum.Severity.Information,"Sync to publish "..name})
			end
		end
	end
	if #changed>0 then
		Include.Save()
		print("[PublishMacro] published "..table.concat(changed,", "))
	end
	return if returns then "" else nil,if #rows>0 then rows else nil
end
]=])

--Macro PublishCompleter
install("GetMacroFunction","RegisterMacroFunction","PublishCompleter",[=[
--!strict
--!optimize 2
--Names written as A,B or <A>,<B<C>>.
local parseNames=function(text:string):{{any}}
	local names:{{any}}={}
	local position:number=1
	while true do
		position=string.find(text,"[^%s,]",position) or #text+1
		if position>#text then return names end
		if string.sub(text,position,position)=="<" then
			local first:number,last:number?=string.find(text,"%b<>",position)
			if first~=position or not last then
				table.insert(names,{string.sub(text,position),position,#text})
				return names
			end
			table.insert(names,{string.sub(text,position+1,(last::number)-1),position,last})
			position=(last::number)+1
		else
			local last:number=(string.find(text,",",position,true) or #text+1)-1
			table.insert(names,{(string.gsub(string.sub(text,position,last),"%s+$","")),position,last})
			position=last+1
		end
	end
end

local findFolded=function(map:{[string]:string},name:string):string?
	local wanted:string=string.lower(name)
	for key,text in map do
		if string.lower(key)==wanted then return text end
	end
	return nil
end

--Every --#def... in a script,wrapped the way Include wraps a local definition.
local definitions=function(source:string,directives:{[string]:boolean}):{[string]:string}
	local found:{[string]:string}={}
	local position:number=1
	while true do
		local start:number?,finish:number?,word:string?=string.find(source,"%-%-#(def[%a_]*)",position)
		if not start then return found end
		position=(finish::number)+1
		local lineStart:number=start
		while lineStart>1 and string.sub(source,lineStart-1,lineStart-1)~="\n" do lineStart-=1 end
		--Only a directive that opens its line.
		if not directives[word::string] or string.find(string.sub(source,lineStart,start-1),"%S") then continue end
		local open:number,close:number?=string.find(source,"^[ \t]*%b<>",position)
		if not close then continue end
		local name:string=string.sub(source,(string.find(source,"<",open,true)::number)+1,close-1)
		local parameterFirst:number?,parameterLast:number?=string.find(source,"^[ \t]*%b()",close+1)
		if not parameterLast then continue end
		local parameters:string=string.sub(source,(string.find(source,"(",parameterFirst::number,true)::number)+1,parameterLast-1)
		local _,bodyOpen,level=string.find(source,"^%s*%-%-%[(=*)%[",parameterLast+1)
		if not bodyOpen then continue end
		local bodyClose:number?,bodyEnd:number?=string.find(source,"]"..(level::string).."]",bodyOpen+1,true)
		if not bodyClose then continue end
		found[name]="return function("..parameters..")\n"..string.sub(source,bodyOpen+1,bodyClose-1).."\nend"
		position=(bodyEnd::number)+1
	end
end

return function(value:string?,...):(string?,{any}?)
	local _,local_headers,_,_,_,returns,_,_,script=...
	local Include=(_G::any).Include
	local names=parseNames(value or "")
	local rows:{any}={}
	local directives:{[string]:boolean}={def_autocomplete=true}
	local locals:{[string]:string}?=nil
	if script and #names>0 then
		local source=game:GetService("ScriptEditorService"):GetEditorSource(script)
		locals=definitions(source,directives)
	end
	local changed:{string}={}
	for _,entry in names do
		local name:string,first:number,last:number=entry[1],entry[2],entry[3]
		--A local definition first,then a local header holding the module source (--#copy works).
		local source:string?=locals and findFolded(locals,name)
		if source then
			source="--!optimize 2\n"..source
		else
			source=findFolded(local_headers or {},name)
		end
		local problem:string?=nil
		if not source then
			problem="No local completer "..name
		elseif next(directives) then
			local chunk,failure=loadstring(source,name)
			if not chunk then problem=name.." does not compile: "..tostring(failure) end
		end
		if problem then
			if returns then error(problem,0) end
			table.insert(rows,{first,last,Enum.Severity.Error,problem})
		elseif Include.GetAutoCompleter(name)~=source then
			if returns then
				Include.RegisterAutoCompleter(name,source)
				table.insert(changed,name)
			else
				table.insert(rows,{first,last,Enum.Severity.Information,"Sync to publish "..name})
			end
		end
	end
	if #changed>0 then
		Include.Save()
		print("[PublishCompleter] published "..table.concat(changed,", "))
	end
	return if returns then "" else nil,if #rows>0 then rows else nil
end
]=])

--Macro PublishLinter
install("GetMacroFunction","RegisterMacroFunction","PublishLinter",[=[
--!strict
--!optimize 2
--Names written as A,B or <A>,<B<C>>.
local parseNames=function(text:string):{{any}}
	local names:{{any}}={}
	local position:number=1
	while true do
		position=string.find(text,"[^%s,]",position) or #text+1
		if position>#text then return names end
		if string.sub(text,position,position)=="<" then
			local first:number,last:number?=string.find(text,"%b<>",position)
			if first~=position or not last then
				table.insert(names,{string.sub(text,position),position,#text})
				return names
			end
			table.insert(names,{string.sub(text,position+1,(last::number)-1),position,last})
			position=(last::number)+1
		else
			local last:number=(string.find(text,",",position,true) or #text+1)-1
			table.insert(names,{(string.gsub(string.sub(text,position,last),"%s+$","")),position,last})
			position=last+1
		end
	end
end

local findFolded=function(map:{[string]:string},name:string):string?
	local wanted:string=string.lower(name)
	for key,text in map do
		if string.lower(key)==wanted then return text end
	end
	return nil
end

--Every --#def... in a script,wrapped the way Include wraps a local definition.
local definitions=function(source:string,directives:{[string]:boolean}):{[string]:string}
	local found:{[string]:string}={}
	local position:number=1
	while true do
		local start:number?,finish:number?,word:string?=string.find(source,"%-%-#(def[%a_]*)",position)
		if not start then return found end
		position=(finish::number)+1
		local lineStart:number=start
		while lineStart>1 and string.sub(source,lineStart-1,lineStart-1)~="\n" do lineStart-=1 end
		--Only a directive that opens its line.
		if not directives[word::string] or string.find(string.sub(source,lineStart,start-1),"%S") then continue end
		local open:number,close:number?=string.find(source,"^[ \t]*%b<>",position)
		if not close then continue end
		local name:string=string.sub(source,(string.find(source,"<",open,true)::number)+1,close-1)
		local parameterFirst:number?,parameterLast:number?=string.find(source,"^[ \t]*%b()",close+1)
		if not parameterLast then continue end
		local parameters:string=string.sub(source,(string.find(source,"(",parameterFirst::number,true)::number)+1,parameterLast-1)
		local _,bodyOpen,level=string.find(source,"^%s*%-%-%[(=*)%[",parameterLast+1)
		if not bodyOpen then continue end
		local bodyClose:number?,bodyEnd:number?=string.find(source,"]"..(level::string).."]",bodyOpen+1,true)
		if not bodyClose then continue end
		found[name]="return function("..parameters..")\n"..string.sub(source,bodyOpen+1,bodyClose-1).."\nend"
		position=(bodyEnd::number)+1
	end
end

return function(value:string?,...):(string?,{any}?)
	local _,local_headers,_,_,_,returns,_,_,script=...
	local Include=(_G::any).Include
	local names=parseNames(value or "")
	local rows:{any}={}
	local directives:{[string]:boolean}={def_linter=true}
	local locals:{[string]:string}?=nil
	if script and #names>0 then
		local source=game:GetService("ScriptEditorService"):GetEditorSource(script)
		locals=definitions(source,directives)
	end
	local changed:{string}={}
	for _,entry in names do
		local name:string,first:number,last:number=entry[1],entry[2],entry[3]
		--A local definition first,then a local header holding the module source (--#copy works).
		local source:string?=locals and findFolded(locals,name)
		if source then
			source="--!optimize 2\n"..source
		else
			source=findFolded(local_headers or {},name)
		end
		local problem:string?=nil
		if not source then
			problem="No local linter "..name
		elseif next(directives) then
			local chunk,failure=loadstring(source,name)
			if not chunk then problem=name.." does not compile: "..tostring(failure) end
		end
		if problem then
			if returns then error(problem,0) end
			table.insert(rows,{first,last,Enum.Severity.Error,problem})
		elseif Include.GetLinter(name)~=source then
			if returns then
				Include.RegisterLinter(name,source)
				table.insert(changed,name)
			else
				table.insert(rows,{first,last,Enum.Severity.Information,"Sync to publish "..name})
			end
		end
	end
	if #changed>0 then
		Include.Save()
		print("[PublishLinter] published "..table.concat(changed,", "))
	end
	return if returns then "" else nil,if #rows>0 then rows else nil
end
]=])

--Completer use_struct
install("GetAutoCompleter","RegisterAutoCompleter","use_struct",[=[
--!strict
--!optimize 2
type Field={name:string,kind:string,nocast:boolean,optional:boolean,index:number,first:number,last:number}
type Struct={fields:{Field},byName:{[string]:Field}}
type Token={kind:string,text:string,first:number,last:number,line:number}

--Each line is "Type Name" or "[n] Type Name".[n] claims that key whatever the order;the others take the
--free keys from 1 in the order written."NOCAST" in front means no cast is added for that field.
--"?" in front means a { } may leave the field out,whatever its type.
--Returns the struct and lint rows.
local parseStruct=function(text:string):(Struct,{any})
	local struct:Struct={fields={},byName={}}
	local rows:{any}={}
	local claimed:{[number]:Field}={}
	local ordered:{Field}={}
	local position:number=1
	while position<=#text do
		local newline:number=string.find(text,"\n",position,true) or #text+1
		local line:string=string.sub(text,position,newline-1)
		local body:string=string.gsub(string.gsub(line,"%-%-.*$",""),"%s+$","")
		local lead:number=#(string.match(body,"^%s*") or "")
		local first:number,last:number=position+lead,position+#body-1
		position=newline+1
		body=string.sub(body,lead+1)
		if body=="" then continue end
		--The tags NOCAST and ? and the claim [n] may come in any order.
		local typed:string=body
		local claim:string?=nil
		local nocast:boolean,optional:boolean=false,false
		while true do
			local uncast:string?=string.match(typed,"^NOCAST%s+(.*)$")
			if uncast then nocast,typed=true,uncast continue end
			local loose:string?=string.match(typed,"^%?%s*(.*)$")
			if loose then optional,typed=true,loose continue end
			local number:string?,rest:string=string.match(typed,"^%[(%d+)%]%s*(.*)$")
			if number and not claim then claim,typed=number,rest continue end
			break
		end
		local kind:string?,name:string?=string.match(typed,"^(.-)%s+([%a_][%w_]*)$")
		if not kind or not name or kind=="" then
			table.insert(rows,{first,last,Enum.Severity.Error,"Write a field as: Type Name, or [n] Type Name"})
			continue
		end
		if struct.byName[name] then
			table.insert(rows,{first,last,Enum.Severity.Error,"Field "..name.." is declared twice"})
			continue
		end
		local field:Field={name=name,kind=kind,nocast=nocast,optional=optional,index=0,first=first,last=last}
		struct.byName[name]=field
		table.insert(struct.fields,field)
		local wanted:number?=tonumber(claim)
		if wanted and wanted<1 then
			table.insert(rows,{first,last,Enum.Severity.Error,"Keys start at 1"})
			table.insert(ordered,field)
		elseif wanted and claimed[wanted] then
			table.insert(rows,{first,last,Enum.Severity.Warning,"["..wanted.."] is already claimed by "..claimed[wanted].name})
			table.insert(ordered,field)
		elseif wanted then
			field.index=wanted
			claimed[wanted]=field
		else
			table.insert(ordered,field)
		end
	end
	local free:number=1
	for _,field in ordered do
		while claimed[free] do free+=1 end
		field.index=free
		claimed[free]=field
	end
	return struct,rows
end

local SYMBOLS:{string}={"...","..=","//=","::","==","~=","<=",">=","..","//","+=","-=","*=","/=","%=","^=","->"}
--Comments are tokens,so a field anchor can be found;blanks are not.
local lex=function(text:string):{Token}
	local tokens:{Token}={}
	local position:number,line:number=1,1
	local longEnd=function(open:number):number?
		local level:string?=string.match(text,"^%[(=*)%[",open)
		if not level then return nil end
		local _,finish=string.find(text,"]"..level.."]",open+#level+2,true)
		return finish or #text
	end
	while position<=#text do
		local char:string=string.sub(text,position,position)
		if string.match(char,"%s") then
			if char=="\n" then line+=1 end
			position+=1
			continue
		end
		local kind:string,last:number="symbol",position
		if string.sub(text,position,position+1)=="--" then
			kind="comment"
			last=longEnd(position+2) or ((string.find(text,"\n",position,true) or #text+1)-1)
		elseif char=="\"" or char=="'" or char=="`" then
			kind="string"
			local scan:number=position+1
			while scan<=#text do
				local found:string=string.sub(text,scan,scan)
				if found=="\\" then scan+=2 continue end
				if found==char or found=="\n" and char~="`" then break end
				scan+=1
			end
			last=math.min(scan,#text)
		elseif char=="[" and longEnd(position) then
			kind="string"
			last=longEnd(position)::number
		elseif string.match(char,"[%a_]") then
			kind="name"
			local _,finish=string.find(text,"^[%w_]+",position)
			last=finish::number
		elseif string.match(char,"%d") or char=="." and string.match(text,"^%.%d",position) then
			kind="number"
			local _,finish=string.find(text,"^[%w_%.]+",position)
			last=finish::number
		else
			for _,symbol in SYMBOLS do
				if string.sub(text,position,position+#symbol-1)==symbol then last=position+#symbol-1 break end
			end
		end
		local word:string=string.sub(text,position,last)
		table.insert(tokens,{kind=kind,text=word,first=position,last=last,line=line})
		for _ in string.gmatch(word,"\n") do line+=1 end
		position=last+1
	end
	return tokens
end

local anchorName=function(token:Token?):string?
	return if token and token.kind=="comment" then string.match(token.text,"^%-%-%[%[%s*([%a_][%w_]*)%s*%]%]$") else nil
end
local nextCode=function(tokens:{Token},index:number):number
	index+=1
	while tokens[index] and tokens[index].kind=="comment" do index+=1 end
	return index
end
--An "if" after one of these is an expression,which has no "end".
local BEFORE_EXPRESSION:{[string]:boolean}={["="]=true,["("]=true,[","]=true,["{"]=true,["["]=true,["return"]=true,["and"]=true,["or"]=true,["not"]=true,[".."]=true,["+"]=true,["-"]=true,["*"]=true,["/"]=true,["=="]=true,["~="]=true,["<"]=true,[">"]=true,["<="]=true,[">="]=true}
--The first token of each entry of the constructor opened at open,and where it closes if it does.
local entries=function(tokens:{Token},open:number):({number},number?)
	local starts:{number}={}
	local depth:number,blocks:number=1,0
	local previous:string,fresh:boolean="{",true
	local index:number=nextCode(tokens,open)
	while tokens[index] do
		local word:string=tokens[index].text
		if fresh and word~="}" then table.insert(starts,index) end
		fresh=false
		if word=="function" then blocks+=1
		elseif blocks>0 and (word=="do" or word=="if" and not BEFORE_EXPRESSION[previous]) then blocks+=1
		elseif blocks>0 and word=="end" then blocks-=1
		elseif word=="{" or word=="(" or word=="[" then depth+=1
		elseif word=="}" or word==")" or word=="]" then
			depth-=1
			if depth==0 then return starts,index end
		elseif (word=="," or word==";") and depth==1 and blocks==0 then fresh=true end
		previous=word
		index=nextCode(tokens,index)
	end
	return starts,nil
end
--The "{" given to the variable named at index on its own line,if any.
local constructorAt=function(tokens:{Token},index:number):number?
	local scan:number=index+1
	while tokens[scan] and tokens[scan].line==tokens[index].line do
		if tokens[scan].text=="=" then
			local open:number=nextCode(tokens,scan)
			return if tokens[open] and tokens[open].text=="{" then open else nil
		end
		scan+=1
	end
	return nil
end
local findHeader=function(name:string,first:{[string]:string}?,second:{[string]:string}?):string?
	local wanted:string=string.lower(name.."_struct")
	for _,set in {first or {},second or {}} do
		for key,text in set do
			if string.lower(key)==wanted then return text end
		end
	end
	return nil
end
--Local struct headers come from the script being edited,others from the Include library.
local headerText=function(name:string):string?
	local active=game:GetService("StudioService").ActiveScript
	if active then
		local source:string=game:GetService("ScriptEditorService"):GetEditorSource(active)
		for title,level,body in string.gmatch(source,"%-%-#header%s*<([%w_]+)>[^\n]*\n%s*%-%-%[(=*)%[(.-)%]%2%]") do
			if string.lower(title)==string.lower(name.."_struct") then return body end
		end
	end
	local include=(_G::any).Include
	return if include then include.GetHeader(name.."_struct") else nil
end

local structFor=function(name:string):Struct?
	local text:string?=headerText(name)
	return if text then (parseStruct(text)) else nil
end
local rowFor=function(start:number,finish:number,text:string,field:Field):{any}
	return {start,finish,text,field.name..": "..field.kind.." ["..field.index.."]"}
end

return function(_value:string?,written:string,position:number,_global:any,_local:any):{any}?
	local before:string=string.sub(written,1,position-1)
	local tokens:{Token}=lex(before)
	local bound:{[string]:string}={}
	local last:Token?=tokens[#tokens]
	if not last or last.last~=#before then
		--Nothing is offered on an empty spot,or accepting it would add text you did not ask for.
		return nil
	end
	--Which variables are marked,and whether the cursor sits on a key of one's constructor.
	for index,token in tokens do
		if token.kind~="name" or tokens[index-1] and (tokens[index-1].text=="." or tokens[index-1].text==":") then continue end
		local anchor:string?=anchorName(tokens[index+1])
		local colon:Token?=tokens[index+2]
		if anchor and (tokens[index-1] and tokens[index-1].text=="local" or colon and colon.text==":") then bound[token.text]=anchor end
		local name:string?=bound[token.text]
		if not name then continue end
		local open:number?=constructorAt(tokens,index)
		if not open then continue end
		local starts,closed=entries(tokens,open)
		if closed or starts[#starts]~=#tokens or last.kind~="name" then continue end
		local struct:Struct?=structFor(name)
		if not struct then return nil end
		local used:{[string]:boolean}={}
		for _,at in starts do
			local marked:string?=anchorName(tokens[at-1])
			if marked then used[marked]=true elseif at~=#tokens then used[tokens[at].text]=true end
		end
		local rows:{any}={}
		for _,field in struct.fields do
			if not used[field.name] then
				table.insert(rows,rowFor(last.first,#before,"--[["..field.name.."]]["..field.index.."]=",field))
			end
		end
		return rows
	end

	local variable:string?,separator:string,partial:string=string.match(before,"([%a_][%w_]*)([%.%[])([%w_]*)$")
	if not variable or not bound[variable] then return nil end
	local struct:Struct?=structFor(bound[variable])
	if not struct then return nil end
	local start:number=position-#partial-1
	local finish:number=position-1
	if separator=="[" and string.sub(written,position,position)=="]" then finish=position end
	--At the start of a line the access is probably assigned to,which takes no cast.Sync adds it to reads.
	local line:string=string.match(before,"[^\n]*$") or ""
	local target:boolean=string.match(line,"^%s*[%a_][%w_]*[%.%[][%w_]*$")~=nil
	local rows:{any}={}
	for _,field in struct.fields do
		local cast:string=if target or field.nocast then "" else "::"..field.kind
		--The label must not begin with "." or "[":Studio drops such a row once a letter is typed.
		table.insert(rows,rowFor(start,finish,"--[["..field.name.."]]["..field.index.."]"..cast,field))
	end
	return rows
end
]=])

--Completer struct
install("GetAutoCompleter","RegisterAutoCompleter","struct",[=[
--!strict
--!optimize 2
local TYPES:{string}={"number","string","boolean","vector","buffer","thread","any","unknown","Vector2","Vector2int16","Vector3","Vector3int16","CFrame","Color3","ColorSequence","ColorSequenceKeypoint","BrickColor","UDim","UDim2","Rect","Region3","Region3int16","Ray","RaycastParams","RaycastResult","OverlapParams","PathWaypoint","Path2DControlPoint","NumberRange","NumberSequence","NumberSequenceKeypoint","TweenInfo","DateTime","Random","Font","Faces","Axes","PhysicalProperties","Enum","EnumItem","RBXScriptSignal","RBXScriptConnection","SharedTable","Secret","Content","CatalogSearchParams","DockWidgetPluginGuiInfo","FloatCurveKey","RotationCurveKey","Instance","Player","Model","BasePart","Part","MeshPart","Folder","Attachment","Camera","Humanoid","Animator","Animation","AnimationTrack","AnimationController","ControllerManager","Motor6D","Weld","WeldConstraint","Sound","Tool","ModuleScript","RemoteEvent","UnreliableRemoteEvent","EditableImage","EditableMesh","GuiObject","ScreenGui","Frame","TextLabel","InputAction","{number}","{string}","()->()"}
return function(_value:string?,written:string,position:number,_global:any,_local:any):{any}?
	local line:string=string.match(string.sub(written,1,position-1),"[^\n]*$") or ""
	--Only once something is typed:a blank line offering types inserts one you did not ask for.
	--Past the tags and the claim,in any order.
	local body:string=string.gsub(line,"^%s*","")
	repeat
		local before:string=body
		body=string.gsub(body,"^NOCAST%s+","")
		body=string.gsub(body,"^%?%s*","")
		body=string.gsub(body,"^%[%d+%]%s*","")
	until body==before
	local partial:string?=string.match(body,"^([%w_{(]+)$")
	if not partial then return nil end
	local rows:{any}={}
	--NOCAST goes once,in front of the type.
	if not string.find(line,"NOCAST%s") and string.sub("nocast",1,#partial)==string.lower(partial) then
		table.insert(rows,{position-#partial,position-1,"NOCAST ","NOCAST"})
	end
	for _,kind in TYPES do
		if string.sub(string.lower(kind),1,#partial)==string.lower(partial) then
			table.insert(rows,{position-#partial,position-1,kind.." ",kind})
		end
	end
	return rows
end
]=])

--Completer Combine
install("GetAutoCompleter","RegisterAutoCompleter","Combine",[=[
--!strict
--!optimize 2
type Stage={name:string,args:string?,first:number,last:number,argsFirst:number}

--The close that matches the open at "from",skipping quoted strings.
local matching=function(text:string,from:number,open:string,close:string):number?
	local depth:number,position:number=0,from
	while position<=#text do
		local char:string=string.sub(text,position,position)
		if char=="\"" or char=="'" or char=="`" then
			position+=1
			while position<=#text do
				local inner:string=string.sub(text,position,position)
				if inner=="\\" then position+=1 elseif inner==char then break end
				position+=1
			end
		elseif char==open then
			depth+=1
		elseif char==close and not (close==">" and string.sub(text,position-1,position-1)=="-") then
			depth-=1
			if depth==0 then return position end
		end
		position+=1
	end
	return nil
end

--Returns the stages,then the first problem as {first,last,message}.
local parseList=function(text:string):({Stage},{any}?)
	local stages:{Stage}={}
	local position:number=1
	while true do
		position=string.find(text,"[^%s,]",position) or #text+1
		if position>#text then return stages,nil end
		if string.sub(text,position,position)~="<" then return stages,{position,#text,"Expected <Name>"} end
		local close:number?=matching(text,position,"<",">")
		if not close then return stages,{position,#text,"Missing >"} end
		local stage:Stage={name=string.sub(text,position+1,close-1),args=nil,first=position,last=close,argsFirst=close+1}
		position=string.find(text,"%S",close+1) or #text+1
		if string.sub(text,position,position)=="(" then
			local finish:number?=matching(text,position,"(",")")
			stage.argsFirst=position+1
			--An unfinished list still completes inside its parentheses.
			stage.args=string.sub(text,position+1,(finish or #text+1)-1)
			table.insert(stages,stage)
			if not finish then return stages,{position,#text,"Missing )"} end
			position=finish+1
		else
			table.insert(stages,stage)
		end
		position=string.find(text,"%S",position) or #text+1
		if position<=#text and string.sub(text,position,position)~="," then
			return stages,{position,#text,"Expected , between entries"}
		end
	end
end

--Splits a region or header body that starts with (<a>,<b>) in a long comment of any level,or on a line
--as --(<a>,<b>) or bare.
--Returns what comes before it,the list without its parentheses,where the list starts,and the rest.
local splitBody=function(text:string):(string?,string,number,string)
	local start:number=string.find(text,"%S") or #text+1
	local level:string?=string.match(text,"^%-%-%[(=*)%[",start)
	if level then
		local open:number=start+#level+4
		local close:number?=string.find(text,"]"..level.."]",open,true)
		if not close then return nil,"",0,text end
		local listed:string?=string.match(string.sub(text,open,close-1),"^%s*%(%s*(<.*)%)%s*$")
		if not listed then return nil,"",0,text end
		return string.sub(text,1,start-1),listed,(string.find(text,"<",open,true)::number),string.sub(text,close+#level+2)
	end
	local newline:number=string.find(text,"\n",start,true) or #text+1
	local line:string=string.gsub(string.sub(text,start,newline-1),"%s+$","")
	local dashes:string=string.match(line,"^%-*%s*") or ""
	local body:string=string.sub(line,#dashes+1)
	local inner:string?=string.match(body,"^%(%s*(<.*)%)$")
	if not inner then return nil,"",0,text end
	local listFirst:number=start+#dashes+(string.find(body,"<",1,true)::number)-1
	return string.sub(text,1,start-1),inner,listFirst,string.sub(text,newline)
end
return function(config:string?,written:string,position:number,...):{any}?
	local global_completers,local_completers=...
	local rows:{any}={}
	local seen:{[string]:boolean}={}
	local run=function(stage:Stage,stageConfig:string?,text:string,at:number,shift:number):()
		--One list serves macros and completion:on Luau code,<struct> means its completer use_struct.
		--A header's plain lines have no --[[Name]] in them.
		local named=function(name:string):any
			return local_completers and local_completers[name] or global_completers and global_completers[name]
		end
		local completer=string.find(text,"--[[",1,true) and named("use_"..stage.name) or named(stage.name)
		if not completer then return end
		--One failing completer does not hide the others.
		local success:boolean,found:any=pcall(completer,stageConfig,text,at,global_completers,local_completers)
		if not success then warn("[Combine] <"..stage.name..">: "..tostring(found)) return end
		for _,row in found or {} do
			local first:number,last:number=row[1]+shift,row[2]+shift
			local key:string=first..":"..last..":"..row[3]
			if not seen[key] then
				seen[key]=true
				table.insert(rows,{first,last,row[3],row[4]})
			end
		end
	end
	local fromBinding:boolean=config~=nil and string.find(config,"<",1,true)~=nil
	local before:string?,inner:string,listFirst:number,rest:string=splitBody(written)
	local stages:{Stage}
	local text:string,shift:number=written,0
	if fromBinding then
		stages=parseList(config::string)
		if before then text,shift=rest,#written-#rest end
	elseif before then
		stages=parseList(inner)
		text,shift=rest,#written-#rest
	elseif string.find(written,"^%s*%(?%s*<") then
		--A func call's argument is the list itself:complete inside one stage's parentheses.
		local offset:number=(string.find(written,"<",1,true)::number)-1
		for _,stage in (parseList(string.sub(written,offset+1))) do
			local first:number=offset+stage.argsFirst
			if stage.args and position>=first and position<=first+#stage.args then
				run(stage,nil,stage.args,position-first+1,first-1)
			end
		end
		return if #rows>0 then rows else nil
	else
		return nil
	end
	--Nothing is offered on the list's own line.
	if position<=shift then return nil end
	for _,stage in stages do
		run(stage,stage.args,text,position-shift,shift)
	end
	return if #rows>0 then rows else nil
end
]=])

--Linter struct
install("GetLinter","RegisterLinter","struct",[=[
--!strict
--!optimize 2
type Field={name:string,kind:string,nocast:boolean,optional:boolean,index:number,first:number,last:number}
type Struct={fields:{Field},byName:{[string]:Field}}
type Token={kind:string,text:string,first:number,last:number,line:number}

--Each line is "Type Name" or "[n] Type Name".[n] claims that key whatever the order;the others take the
--free keys from 1 in the order written."NOCAST" in front means no cast is added for that field.
--"?" in front means a { } may leave the field out,whatever its type.
--Returns the struct and lint rows.
local parseStruct=function(text:string):(Struct,{any})
	local struct:Struct={fields={},byName={}}
	local rows:{any}={}
	local claimed:{[number]:Field}={}
	local ordered:{Field}={}
	local position:number=1
	while position<=#text do
		local newline:number=string.find(text,"\n",position,true) or #text+1
		local line:string=string.sub(text,position,newline-1)
		local body:string=string.gsub(string.gsub(line,"%-%-.*$",""),"%s+$","")
		local lead:number=#(string.match(body,"^%s*") or "")
		local first:number,last:number=position+lead,position+#body-1
		position=newline+1
		body=string.sub(body,lead+1)
		if body=="" then continue end
		--The tags NOCAST and ? and the claim [n] may come in any order.
		local typed:string=body
		local claim:string?=nil
		local nocast:boolean,optional:boolean=false,false
		while true do
			local uncast:string?=string.match(typed,"^NOCAST%s+(.*)$")
			if uncast then nocast,typed=true,uncast continue end
			local loose:string?=string.match(typed,"^%?%s*(.*)$")
			if loose then optional,typed=true,loose continue end
			local number:string?,rest:string=string.match(typed,"^%[(%d+)%]%s*(.*)$")
			if number and not claim then claim,typed=number,rest continue end
			break
		end
		local kind:string?,name:string?=string.match(typed,"^(.-)%s+([%a_][%w_]*)$")
		if not kind or not name or kind=="" then
			table.insert(rows,{first,last,Enum.Severity.Error,"Write a field as: Type Name, or [n] Type Name"})
			continue
		end
		if struct.byName[name] then
			table.insert(rows,{first,last,Enum.Severity.Error,"Field "..name.." is declared twice"})
			continue
		end
		local field:Field={name=name,kind=kind,nocast=nocast,optional=optional,index=0,first=first,last=last}
		struct.byName[name]=field
		table.insert(struct.fields,field)
		local wanted:number?=tonumber(claim)
		if wanted and wanted<1 then
			table.insert(rows,{first,last,Enum.Severity.Error,"Keys start at 1"})
			table.insert(ordered,field)
		elseif wanted and claimed[wanted] then
			table.insert(rows,{first,last,Enum.Severity.Warning,"["..wanted.."] is already claimed by "..claimed[wanted].name})
			table.insert(ordered,field)
		elseif wanted then
			field.index=wanted
			claimed[wanted]=field
		else
			table.insert(ordered,field)
		end
	end
	local free:number=1
	for _,field in ordered do
		while claimed[free] do free+=1 end
		field.index=free
		claimed[free]=field
	end
	return struct,rows
end

local SYMBOLS:{string}={"...","..=","//=","::","==","~=","<=",">=","..","//","+=","-=","*=","/=","%=","^=","->"}
--Comments are tokens,so a field anchor can be found;blanks are not.
local lex=function(text:string):{Token}
	local tokens:{Token}={}
	local position:number,line:number=1,1
	local longEnd=function(open:number):number?
		local level:string?=string.match(text,"^%[(=*)%[",open)
		if not level then return nil end
		local _,finish=string.find(text,"]"..level.."]",open+#level+2,true)
		return finish or #text
	end
	while position<=#text do
		local char:string=string.sub(text,position,position)
		if string.match(char,"%s") then
			if char=="\n" then line+=1 end
			position+=1
			continue
		end
		local kind:string,last:number="symbol",position
		if string.sub(text,position,position+1)=="--" then
			kind="comment"
			last=longEnd(position+2) or ((string.find(text,"\n",position,true) or #text+1)-1)
		elseif char=="\"" or char=="'" or char=="`" then
			kind="string"
			local scan:number=position+1
			while scan<=#text do
				local found:string=string.sub(text,scan,scan)
				if found=="\\" then scan+=2 continue end
				if found==char or found=="\n" and char~="`" then break end
				scan+=1
			end
			last=math.min(scan,#text)
		elseif char=="[" and longEnd(position) then
			kind="string"
			last=longEnd(position)::number
		elseif string.match(char,"[%a_]") then
			kind="name"
			local _,finish=string.find(text,"^[%w_]+",position)
			last=finish::number
		elseif string.match(char,"%d") or char=="." and string.match(text,"^%.%d",position) then
			kind="number"
			local _,finish=string.find(text,"^[%w_%.]+",position)
			last=finish::number
		else
			for _,symbol in SYMBOLS do
				if string.sub(text,position,position+#symbol-1)==symbol then last=position+#symbol-1 break end
			end
		end
		local word:string=string.sub(text,position,last)
		table.insert(tokens,{kind=kind,text=word,first=position,last=last,line=line})
		for _ in string.gmatch(word,"\n") do line+=1 end
		position=last+1
	end
	return tokens
end

local anchorName=function(token:Token?):string?
	return if token and token.kind=="comment" then string.match(token.text,"^%-%-%[%[%s*([%a_][%w_]*)%s*%]%]$") else nil
end
local nextCode=function(tokens:{Token},index:number):number
	index+=1
	while tokens[index] and tokens[index].kind=="comment" do index+=1 end
	return index
end
--An "if" after one of these is an expression,which has no "end".
local BEFORE_EXPRESSION:{[string]:boolean}={["="]=true,["("]=true,[","]=true,["{"]=true,["["]=true,["return"]=true,["and"]=true,["or"]=true,["not"]=true,[".."]=true,["+"]=true,["-"]=true,["*"]=true,["/"]=true,["=="]=true,["~="]=true,["<"]=true,[">"]=true,["<="]=true,[">="]=true}
--The first token of each entry of the constructor opened at open,and where it closes if it does.
local entries=function(tokens:{Token},open:number):({number},number?)
	local starts:{number}={}
	local depth:number,blocks:number=1,0
	local previous:string,fresh:boolean="{",true
	local index:number=nextCode(tokens,open)
	while tokens[index] do
		local word:string=tokens[index].text
		if fresh and word~="}" then table.insert(starts,index) end
		fresh=false
		if word=="function" then blocks+=1
		elseif blocks>0 and (word=="do" or word=="if" and not BEFORE_EXPRESSION[previous]) then blocks+=1
		elseif blocks>0 and word=="end" then blocks-=1
		elseif word=="{" or word=="(" or word=="[" then depth+=1
		elseif word=="}" or word==")" or word=="]" then
			depth-=1
			if depth==0 then return starts,index end
		elseif (word=="," or word==";") and depth==1 and blocks==0 then fresh=true end
		previous=word
		index=nextCode(tokens,index)
	end
	return starts,nil
end
--The "{" given to the variable named at index on its own line,if any.
local constructorAt=function(tokens:{Token},index:number):number?
	local scan:number=index+1
	while tokens[scan] and tokens[scan].line==tokens[index].line do
		if tokens[scan].text=="=" then
			local open:number=nextCode(tokens,scan)
			return if tokens[open] and tokens[open].text=="{" then open else nil
		end
		scan+=1
	end
	return nil
end
local findHeader=function(name:string,first:{[string]:string}?,second:{[string]:string}?):string?
	local wanted:string=string.lower(name.."_struct")
	for _,set in {first or {},second or {}} do
		for key,text in set do
			if string.lower(key)==wanted then return text end
		end
	end
	return nil
end
return function(text:string):{any}?
	local _,rows=parseStruct(text)
	return if #rows>0 then rows else nil
end
]=])

--Linter Combine
install("GetLinter","RegisterLinter","Combine",[=[
--!strict
--!optimize 2
type Stage={name:string,args:string?,first:number,last:number,argsFirst:number}

--The close that matches the open at "from",skipping quoted strings.
local matching=function(text:string,from:number,open:string,close:string):number?
	local depth:number,position:number=0,from
	while position<=#text do
		local char:string=string.sub(text,position,position)
		if char=="\"" or char=="'" or char=="`" then
			position+=1
			while position<=#text do
				local inner:string=string.sub(text,position,position)
				if inner=="\\" then position+=1 elseif inner==char then break end
				position+=1
			end
		elseif char==open then
			depth+=1
		elseif char==close and not (close==">" and string.sub(text,position-1,position-1)=="-") then
			depth-=1
			if depth==0 then return position end
		end
		position+=1
	end
	return nil
end

--Returns the stages,then the first problem as {first,last,message}.
local parseList=function(text:string):({Stage},{any}?)
	local stages:{Stage}={}
	local position:number=1
	while true do
		position=string.find(text,"[^%s,]",position) or #text+1
		if position>#text then return stages,nil end
		if string.sub(text,position,position)~="<" then return stages,{position,#text,"Expected <Name>"} end
		local close:number?=matching(text,position,"<",">")
		if not close then return stages,{position,#text,"Missing >"} end
		local stage:Stage={name=string.sub(text,position+1,close-1),args=nil,first=position,last=close,argsFirst=close+1}
		position=string.find(text,"%S",close+1) or #text+1
		if string.sub(text,position,position)=="(" then
			local finish:number?=matching(text,position,"(",")")
			stage.argsFirst=position+1
			--An unfinished list still completes inside its parentheses.
			stage.args=string.sub(text,position+1,(finish or #text+1)-1)
			table.insert(stages,stage)
			if not finish then return stages,{position,#text,"Missing )"} end
			position=finish+1
		else
			table.insert(stages,stage)
		end
		position=string.find(text,"%S",position) or #text+1
		if position<=#text and string.sub(text,position,position)~="," then
			return stages,{position,#text,"Expected , between entries"}
		end
	end
end

--Splits a region or header body that starts with (<a>,<b>) in a long comment of any level,or on a line
--as --(<a>,<b>) or bare.
--Returns what comes before it,the list without its parentheses,where the list starts,and the rest.
local splitBody=function(text:string):(string?,string,number,string)
	local start:number=string.find(text,"%S") or #text+1
	local level:string?=string.match(text,"^%-%-%[(=*)%[",start)
	if level then
		local open:number=start+#level+4
		local close:number?=string.find(text,"]"..level.."]",open,true)
		if not close then return nil,"",0,text end
		local listed:string?=string.match(string.sub(text,open,close-1),"^%s*%(%s*(<.*)%)%s*$")
		if not listed then return nil,"",0,text end
		return string.sub(text,1,start-1),listed,(string.find(text,"<",open,true)::number),string.sub(text,close+#level+2)
	end
	local newline:number=string.find(text,"\n",start,true) or #text+1
	local line:string=string.gsub(string.sub(text,start,newline-1),"%s+$","")
	local dashes:string=string.match(line,"^%-*%s*") or ""
	local body:string=string.sub(line,#dashes+1)
	local inner:string?=string.match(body,"^%(%s*(<.*)%)$")
	if not inner then return nil,"",0,text end
	local listFirst:number=start+#dashes+(string.find(body,"<",1,true)::number)-1
	return string.sub(text,1,start-1),inner,listFirst,string.sub(text,newline)
end
return function(text:string):{any}?
	local before:string?,inner:string,listFirst:number,rest:string=splitBody(text)
	if not before then return {{1,math.max(1,#text),Enum.Severity.Error,"Write the list on the first line:--(<a>,<b>)"}} end
	local rows:{any}={}
	local stages,problem=parseList(inner)
	if problem then table.insert(rows,{listFirst+problem[1]-1,listFirst+problem[2]-1,Enum.Severity.Error,problem[3]}) end
	local shift:number=#text-#rest
	for _,stage in stages do
		local nameFirst:number,nameLast:number=listFirst+stage.first-1,listFirst+stage.last-1
		local source:string?=(_G::any).Include.GetLinter(stage.name)
		local success:boolean,found:any=false,"No global linter <"..stage.name..">"
		if source then
			local chunk,failure=loadstring(source,stage.name)
			if chunk then success,found=pcall(function() return chunk()(rest) end) else found=failure end
		end
		if not success then
			table.insert(rows,{nameFirst,nameLast,Enum.Severity.Error,tostring(found)})
			continue
		end
		for _,row in found or {} do
			table.insert(rows,{row[1]+shift,row[2]+shift,row[3],row[4]})
		end
	end
	return if #rows>0 then rows else nil
end
]=])

if added+updated>0 then Include.Save() end
print("[stdlib] "..added.." added,"..updated.." replaced,"..same.." already current")
