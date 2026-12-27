# #Include

<img src="logo.png" alt="#Include logo" width="128">

Programmable source preprocessing for Roblox Studio. Write reusable Luau, define a macro, or give your project its own small language. Press Sync and inspect the Luau that goes into your scripts.

[Install free from the Creator Store](https://create.roblox.com/store/asset/132458406454669/Include) · [GitHub releases](https://github.com/YarikSuperpro/Include/releases) · [Original DevForum thread](https://devforum.roblox.com/t/4107913)

[Macro reference and AI coding guide](LLM.md) · [Repository instructions](AGENTS.md)

## Try it

1. Install #Include and open the `#Include` toolbar button in Studio.
2. Put this in a scratch Script. Set the Sync path to that script or its containing service and press Sync.
3. Read the generated line between the `--#func` and `--\func` markers. Run the Script to print `Built in Studio`.

```luau
--#def_func<Say>(value:string)
--[[
return "print("..string.format("%q",value)..")"
]]

--#func<Say>(Built in Studio)

--\func
```

The macro runs during preprocessing. Its return value becomes the source `print("Built in Studio")`. The generated code runs as ordinary Luau. You can read it, diff it, and ship it with the rest of your project.

To build from source, put the release's `Include.luau` into a Script in a scratch place. Select it in Explorer and use Studio's **Save as Local Plugin** command. Run one copy of Include at a time. The [Studio plugin guide](https://create.roblox.com/docs/studio/plugins) covers local installation.

## Directives

| Directive | What it does |
| --- | --- |
| `--#header<Name>` | Defines a local header in the long comment immediately below the declaration. |
| `--#copy<Name>` … `--\copy` | Makes the executable body a local header while keeping it in place. |
| `--#include<Name>` … `--\include` | Copies a header's source into a generated region. |
| `--#def_func<Name>(value)` | Defines a local macro. Its body goes in the long comment immediately below the declaration. |
| `--#func<Name>(raw input)` … `--\func` | Runs a macro and inserts the Luau it returns. |
| `--#live<Name>` … `--\live` | Passes the current executable body to a macro and replaces it on Sync. |
| `--#def_autocomplete<Name>(...)` / `--#def_linter<Name>(text)` | Defines a local editor provider. |

The inline form also works, for example `--[[#include<Name>]]generated code--[[\include]]`. Directive names can contain balanced angle brackets, such as `S<S>4`. Local definitions can override global library entries of the same name. Preprocessing skips markers inside strings and treats generated regions as flat.

Macros receive `value, headers, local_headers, global_functions, local_functions, env, returns, ast, index`. The namespaces contain callable macros, so a macro can delegate explicitly. The `env` table is shared in source order within one script pass and rebuilt for the next pass. `returns` is true during generation and false during analysis. `ast` is the shared scanner buffer. Read the directive kind directly with `buffer.readu8(ast,index)`. Argument 9 is its byte offset. [See the layout and nested call example](LLM.md#read-the-calling-directive). The first return is source text or `nil` to clear the generated region. The optional second return is diagnostic rows for the raw argument.

A header can bind a completer and linter with `--#header<Config>&<Complete>()::<Check>`. A macro invocation can bind a completer with `--#func<Name>(input)&<Complete>(config)`. For executable regions use `--#live<Name>&<Complete>(config)` or `--#copy<Name>&<Complete>()::<Check>`. Type between the angle brackets in `&<>` to choose a local or global completer. Both argument lists on `#func` are optional. Omitting a list passes `nil` and an explicit `()` passes an empty string. Autocomplete and lint ranges use 1-based inclusive UTF-8 byte offsets. The Syntax tab has the complete examples.

## Build a generator for your own format

Decide what your input should look like. Store a schema in a header, write a macro that emits the Luau you want, and drive Sync from the Studio UI or the `_G.Include` API. A macro can use the callable namespaces to compose generators. Editor providers let you add autocomplete and linting for your input format.

The release includes `StructBufferDemo.luau`, a tech demo of one struct implementation. Its macro reads an ABI header, remembers declared buffers in `env`, then emits operations like these:

```luau
local MyStruct=buffer.create(12)
buffer.writeu32(MyStruct,0,1)
buffer.writeu32(MyStruct,4,4)
buffer.writeu32(MyStruct,8,67)
buffer.writeu32(MyStruct,4,99)
```

That final line is the output for `MyStruct.Y = 99` in the demo language. The macro resolves the field offset during Sync. The struct syntax and layout rules are defined in the demo.

## Studio workflow

- To add a global header, open Headers and click New (the script icon with an H). Name it and confirm. Type your code in the editor Include opens, then click the floppy disk icon to Save. With no text selected in that header’s own editor, Save copies the full source.
- To edit a header, select it in the list and click View (the eye icon). Edit its source, click Save, then Sync to refresh the generated copies. Save also accepts selected text from another script as the new header body.
- To delete a header, select it, click the red X, and confirm.
- Sync applies the path shown in the widget. A path such as `ServerScriptService` keeps the run scoped. An empty path covers the game under Sync's normal exclusions.
- To bind Sync to **Ctrl+H**, open Studio’s **File → Customize Shortcuts**, search for **Sync Headers**, click its shortcut field, press **Ctrl+H**, and apply the change. It runs the same action as the Sync button. [Studio shortcut settings](https://create.roblox.com/docs/studio/setup)
- JSON and YSHD library exports preserve the four library sections. Merge imports keep your current Sync path. Replace imports use the path from the export. Back up existing libraries before updating. The current binary decoder accepts the current YSHD layout.

Macro and provider bodies execute in Studio. Review imported definitions as you would any Studio tooling code. Edit generator input or the header if you want a change to survive Sync.

## Typed Studio API

Include ships with the `IncludeAPI` header. Add `--#include <IncludeAPI>` and `--\include` to a Studio tooling script, then Sync. The generated block reads `_G.Include`, waits for initialization if needed, and exposes a typed local named `__Include`. Here is the expanded block:

```luau
--#include <IncludeAPI>
local __Include:{RegisterHeader:(name:string,source:string)->();RegisterMacroFunction:(name:string,source:string)->();RegisterAutoCompleter:(name:string,source:string)->();RegisterLinter:(name:string,source:string)->();GetHeader:(name:string)->string?;GetMacroFunction:(name:string)->string?;GetAutoCompleter:(name:string)->string?;GetLinter:(name:string)->string?;ListHeaders:()->{string};ListMacroFunctions:()->{string};ListAutoCompleters:()->{string};ListLinters:()->{string};DeleteHeader:(name:string)->boolean;DeleteMacroFunction:(name:string)->boolean;DeleteAutoCompleter:(name:string)->boolean;DeleteLinter:(name:string)->boolean;Update:(script:LuaSourceContainer)->boolean;UpdateAll:()->(number,number);UpdatePath:()->(number,number);SetPath:(path:string)->boolean;Load:((data:string|LuaSourceContainer)->boolean)&((data:string|LuaSourceContainer,merge:boolean,skipConflicts:boolean?)->boolean);ExportBinary:(promptSave:boolean?)->string;ExportJSON:(promptSave:boolean?)->string;Save:()->();PromptEraseData:()->()}=_G.Include;if not __Include then local T:{thread}=_G.IncludeWait;if not T then T={};_G.IncludeWait=T end;table.insert(T,coroutine.running());coroutine.yield();__Include=_G.Include::typeof(__Include) end
--\include
```

Use `__Include.RegisterHeader(name,source)` to register a header, or `__Include.Update(target)` to rebuild one script. `__Include.SetPath("ServerScriptService")` updates the Sync path and returns `true`. An invalid path returns `false` and leaves the current path in place. Pass an empty string to set the scope to the whole game, and call `__Include.UpdatePath()` when you want to run Sync.

For a quick Studio Command Bar call with Include already loaded, you can use `_G.Include` directly. If you have an older saved copy of the stock `IncludeAPI` header, update its body from the block above and Sync again to refresh its type.

## The New Luau Order

TNLØ is the project behind #Include. If the information is already available at build time, prove why the player needs to pay for resolving it again. INCLUDE is the foundation. INERT explores removing avoidable runtime work, and FISSION explores ahead-of-time UI generation. Those last two are directions for future work.

Built by Yarik_superpro. [Apache License 2.0](LICENSE).

