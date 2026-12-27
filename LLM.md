# #Include for Luau generators and coding agents

#Include rewrites source in Roblox Studio. The game executes the Luau left between the markers. Keep the input, markers and generated code together in source control. Edit the definition or invocation, Sync the target and inspect the diff. Run another Sync to verify stable output for deterministic generators.

## Pick the directive by who owns the body

| Input | Directive | What happens on Sync |
| --- | --- | --- |
| Commented source or data | `--#header<Name>` followed by `--[[body]]` | Defines a script-local header. |
| Executable source | `--#copy<Name>` … `--\copy` | Keeps the body in place and exposes it as a local header. |
| A header name | `--#include<Name>` … `--\include` | Replaces the region with the selected header. |
| Raw text between parentheses | `--#func<Name>(input)` … `--\func` | Replaces the region with the macro's first return. |
| The existing code itself | `--#live<Name>` … `--\live` | Transforms the current region in place. Each Sync reads the previous output. |

Use the same name in both `#copy` and `#include` when copying executable code. Local entries override global entries of their own kind. Use `--[=[...]=]` or a longer delimiter for definitions containing `]]`. Angle brackets in names balance, so `--#include<S<S>4>` is valid. Keep generated regions flat. Compose macros through their function namespaces.

Here is a complete scratch ModuleScript. Sync it, then check that it returns 32.

```lua
--#header<Players>
--[[16]]

--#def_func<Double>(value,headers,local_headers)
--[[
local n=tonumber(local_headers[value] or headers[value])
return "local capacity="..tostring(n*2)
]]

--#func<Double>(Players)
--\func
return capacity
```

Inline markers each have their own long comment. Keep the generated source outside those comments.

```lua
--[[#copy<Cap>]]local CAP=16--[[\copy]]
--[[#include<Cap>]]local CAP=16--[[\include]]
--[[#func<Double>(Players)]]local capacity=32--[[\func]]
--[[#live<Identity>]]local x=1--[[\live]]
```

These are independent syntax examples. Define a live identity transform with `--#def_func<Identity>(value)` followed by `--[[return value]]`. A live macro returning `nil` clears the region on Sync. Return the original source to preserve it.

## Macro contract

Local definitions use `--#def_func<Name>(...)` followed by a long comment containing the function body. A global entry in Functions is ModuleScript source returning a function. Keep macros synchronous. Declare only the leading parameters you use. When you need a later parameter, keep every earlier position.

| # | Argument | Meaning |
| --- | --- | --- |
| 1 | `value` | Raw argument text. Missing parentheses supply `nil`, empty parentheses supply `""`. A live call supplies the executable region including its framing whitespace. |
| 2, 3 | `headers,local_headers` | Global and script-local header source by name. |
| 4, 5 | `global_functions,local_functions` | Callable macro namespaces. Choose the delegate explicitly. |
| 6 | `env` | Shared mutable state for this script pass, in source order. Each new pass starts fresh. |
| 7 | `returns` | True during generation. False during analysis, which consumes the second return. |
| 8 | `ast` | The actual scanner buffer for the current source pass. Treat it as read-only. |
| 9 | `index` | Byte offset of the calling directive in the buffer. Use it directly with buffer readers. |

Return generated source or `nil`, followed optionally by an array of diagnostic rows. Perform validation before skipping generation in analysis. Keep state updates that later validators depend on in both phases. Gate side effects with `returns`. Existing definitions that use fewer parameters work unchanged.

## Read the calling directive

`ast` is Include's flat scanner token stream. It contains positions and kinds. For source text use the macro argument and header namespaces. The plugin shares the same buffer with its editor cache and may modify it during later edits. Do not write to it or retain it after the pass.

```lua
local count=buffer.readu32(ast,0)
local kind=buffer.readu8(ast,index)
local line=buffer.readu32(ast,index+1)
local column=buffer.readu32(ast,index+5)
```

The first four bytes hold the number of records. The first token begins at byte 4, the second at 29. Move to the next record with `index+25` and the previous one with `index-25`. The valid record starts run from 4 through `4+(count-1)*25` when the count is positive. Capacity can exceed the used space. Strings and definitions occupy records too.

| Offset from `index` | Reader | Field |
| --- | --- | --- |
| +0 | `buffer.readu8` | Token kind. |
| +1 | `buffer.readu32` | Opening line, 1-based. |
| +5 | `buffer.readu32` | Opening byte column, 1-based. |
| +9 | `buffer.readu32` | Content start relative to the opening line's first byte, 1-based. A multiline marker can make this exceed the opening line length. |
| +13 | `buffer.readu32` | Closing line. Zero indicates an unfinished token. |
| +17 | `buffer.readu32` | First byte column of the closer on the closing line. |
| +21 | `buffer.readu32` | Byte column immediately after the closer on that line. |

Kinds are 1 for long comments and long strings, 2 for double-quoted strings, 3 for single-quoted strings, 4 for backtick strings, 5 for include, 6 for header, 7 for function calls and definitions, 8 for autocomplete definitions, 9 for linter definitions, 10 for copy and 11 for live. A kind of 7 alone does not establish that a scanned record is a call. The current top-level macro invocation already has a known call site. A completed paired block records the closer on its opener.

### A macro that calls another macro

Paste this in a separate scratch ModuleScript. The outer macro delegates to a local function. The child generates a line number for a normal call and rewrites a line-number assignment in a live region. It can inspect the original caller even though its own definition is elsewhere.

```lua
--#def_func<Location>(value,headers,local_headers,global_functions,local_functions,env,returns,ast:buffer,index:number)
--[[
local line=buffer.readu32(ast,index+1)
if not returns then return nil end
if buffer.readu8(ast,index)==11 then
    return (string.gsub(value,"local liveLine=%d+","local liveLine="..line,1))
end
return "local callLine="..line
]]

--#def_func<Delegate>(value,headers,local_headers,global_functions,local_functions,env,returns,ast,index)
--[[
local child=local_functions.Location or global_functions.Location
return child(value,headers,local_headers,global_functions,local_functions,env,returns,ast,index)
]]

--#func<Delegate>()
local callLine=0
--\func

--#live<Delegate>
local liveLine=0
--\live

return callLine,liveLine
```

Positions describe the input at the start of the pass. An earlier expansion that adds lines will shift later markers in the output, so the example reserves one generated line in advance. Sync twice. The two numbers should match the lines containing the two opening directives. Insert a blank line above both markers and Sync again. Both numbers should increase by one. The live pattern also matches a number written by an earlier Sync.

Include supplies the nine arguments to the outer call. You control what you pass to a delegate. Forward `ast,index` explicitly to preserve the original call site. A callable reached through a namespace has no separate directive of its own. Preserve both return values if you need the child's diagnostics. If you transform the child's input, remap its byte offsets back to the raw input before returning them.

## Editor providers

- `--#def_autocomplete<Suggest>(config,written,position,global_completers,local_completers)` receives a config string or nil, the raw body or argument, a 1-based insertion position and two namespaces. Return rows of `{first,last,replacement,label?}`.
- `--#def_linter<Check>(text)` receives raw text and returns rows of `{first,last,Enum.Severity.Warning,"message"}`. Macro second returns use the same row format.
- Use 1-based inclusive UTF-8 byte positions relative to the input. Set `last=first-1` for an insertion or point diagnostic. A leading LF in a live body occupies byte 1.
- Bind a provider with `--#func<Generate>(raw)&<Suggest>(config)` or `--#live<Transform>&<Suggest>(config)`. Type inside `&<>` to choose a local or global name. The completer config belongs to the provider. Attach a separate linter to `--#copy<Config>&<Suggest>()::<Check>` or `--#header<Config>::<Check>&<Suggest>()`. For a named macro use its second return for linting.

## Check the result

1. Sync a scratch script with a narrowly scoped path. Inspect the expanded Luau and run it with known inputs. The editor can reuse unchanged analysis results. An explicit Sync requests generation again.
2. Test absent and empty arguments, inline and multiline regions, and a second Sync. Include a literal that looks like a directive to check scanner ownership.
3. Check that diagnostics refer to the original text. If your generator reads the AST, test moving a marker and adding a quoted string before it. Both operations can change its metadata.
4. Edit the definition when changing generated code. Sync and review the generated changes together with the definition. Use `_G.Include.Update(target)` from Studio tooling for one exact target. Inside a macro, access `_G.Include` directly. Never yield or recursively Sync the script being expanded.
