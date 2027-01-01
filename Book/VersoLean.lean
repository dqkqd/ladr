import VersoManual

open Lean Elab Command
open Verso Doc Elab Genre.Manual ArgParse Code Highlighted WebAssets Output Html
open Verso.Genre.Manual.InlineLean
open Verso.Genre.Manual.InlineLean.Scopes
  (getScopes setScopes getBinderIds setBinderIds)
open SubVerso.Highlighting

namespace Book

private meta def abbrevFirstLine (width : Nat) (str : String) : String :=
  let str := str.trimAsciiStart
  let short := str.take width |>.replace "\n" "⏎"
  if short.toSlice == str then short else short ++ "…"

/--
One command from a Lean code block, together with the informational messages
(such as `#eval` and `#check` output) that it produced.
-/
structure LeanOutputItem where
  code : Highlighted
  outputs : Array Highlighted.Message
deriving ToJson, FromJson, Repr

private def decodeLeanItems? (payload : String) : Except String (Array LeanOutputItem) := do
  let j ← Json.parse payload
  FromJson.fromJson? (α := Array LeanOutputItem) j

private def severityClass : Highlighted.Span.Kind → String
  | .error => "error"
  | .warning => "warning"
  | .info => "information"

block_extension Block.leanWithOutput
    (payload : String)
    (file : Option System.FilePath := none)
    (range : Option Lsp.Range := none)
    via withHighlighting where
  init s := s.addQuickJumpMapper exampleDomain exampleDomainMapper
  data :=
    let segments := (decodeLeanItems? payload).toOption.getD #[]
    let full : Highlighted :=
      segments.foldl (fun acc seg => acc ++ seg.code) Highlighted.empty
    let defined := definedNames full
    Json.arr #[Json.str payload, ToJson.toJson defined, ToJson.toJson file, ToJson.toJson range]

  traverse id data _ := do
    let .arr #[_, defined, _, _] := data
      | reportError "Expected four-element JSON for Lean code" *> pure none
    match FromJson.fromJson? defined with
    | .error err =>
      reportError <| "Couldn't deserialize Lean code while traversing block example: " ++ err
      pure none
    | .ok (defs : Array (Name × String)) =>
      saveExampleDefs id defs
      pure none

  toTeX :=
    open Verso.Output.TeX in
    open Verso.Doc.TeX in
    some <| fun _ _ _ data _ => do
      let .arr #[payloadJson, _, _, _] := data
        | reportError "Expected four-element JSON for Lean code" *> pure .empty
      let .str payload := payloadJson
        | reportError "Expected payload string for Lean code" *> pure .empty
      match decodeLeanItems? payload with
      | .error err =>
        reportError <| "Couldn't deserialize Lean code block while rendering TeX: " ++ err
        pure .empty
      | .ok segments => do
        let mut out : TeX := .empty
        for seg in segments do
          out := out ++ (← seg.code.toTeX (g := Verso.Genre.Manual)
            (m := ReaderT ExtensionImpls (BuildLogT IO)))
          for msg in seg.outputs do
            out := out ++ (← msg.toTeX (g := Verso.Genre.Manual)
              (m := ReaderT ExtensionImpls (BuildLogT IO)))
        pure out

  toHtml :=
    open Verso.Output.Html in
    some <| fun _ _ _ data _ => do
      let .arr #[payloadJson, _, _, _] := data
        | reportError "Expected four-element JSON for Lean code" *> pure .empty
      let .str payload := payloadJson
        | reportError "Expected payload string for Lean code" *> pure .empty
      match decodeLeanItems? payload with
      | .error err =>
        reportError <| "Couldn't deserialize Lean code block while rendering HTML: " ++ err
        pure .empty
      | .ok segments => do
        let mut content : Html := .empty
        let mut rest := segments
        while let some seg := rest[0]? do
          rest := rest.extract 1 rest.size
          content := content ++ (← seg.code.toHtml (g := Verso.Genre.Manual))
          for msg in seg.outputs do
            let msgHtml ← msg.toHtml (expandTraces := []) (g := Verso.Genre.Manual)
            content := content ++ html%{
              <span class={s!"lean-output inline-output {severityClass msg.severity}"}>
                {msgHtml}
              </span>
            }
          if !seg.outputs.isEmpty then
            let hasMoreCode := rest.any fun s => !s.code.toString.trimAscii.isEmpty
            if hasMoreCode then
              content := content ++ html%{<span class="inter-text">{"\n"}</span>}
        pure html%{
          <code class="hl lean block" data-lean-context="examples">
            {content}
          </code>
        }

private meta def toHighlightedLeanBlockWithOutput [Literal k] (shouldShow : Bool)
    (segments : Array LeanOutputItem) (str : TSyntax k) : DocElabM Term := do
  if !shouldShow then
    return ← ``(Verso.Doc.Block.concat #[])

  let col? := (← getRef).getPos? |>.map (← getFileMap).utf8PosToLspPos |>.map (·.character)
  let mut segments := segments.map fun seg =>
    let code := match col? with
      | none => seg.code
      | some col => seg.code.deIndent col
    let code := if seg.outputs.isEmpty then code else code.trimRight
    { seg with code }
  if !segments.isEmpty then
    segments := segments.modify 0 fun seg =>
      { seg with code := seg.code.trimLeadingBlankLines.elideRedundantProofStates }
    segments := segments.modify (segments.size - 1) fun seg =>
      { seg with code := seg.code.trimRight.elideRedundantProofStates }
  let range := str.raw.getRange?
  let range := range.map (← getFileMap).utf8RangeToLspRange
  let file := some (← getFileName)
  let payload := (ToJson.toJson segments).compress
  `(Verso.Doc.Block.other
      (Book.Block.leanWithOutput $(quote payload) $(quote file) $(quote range))
      #[Verso.Doc.Block.code $(quote (Literal.decode str))])

/--
Elaborates a Lean code block command by command and attaches each command's
informational output to that command, so it can be rendered directly beneath it.
-/
private meta def elabCommandsWithOutput [Literal k] (config : LeanBlockConfig)
    (str : TSyntax k)
    (toHighlightedLeanContent :
      (shouldShow : Bool) → (segments : Array LeanOutputItem) → (str : TSyntax k) →
        DocElabM Term) :
    DocElabM Term :=
  withoutAsync <| do
    PointOfInterest.save (← getRef)
      ((config.name.map (·.toString)).getD (abbrevFirstLine 20 (Literal.decode str)))
      (kind := Lsp.SymbolKind.file)
      (detail? := some ("Lean code" ++ config.outlineMeta))

    let origScopes ← if config.fresh then pure [{header := ""}] else getScopes

    let origScopes := origScopes.modifyHead fun sc =>
      let opts := Elab.async.set sc.opts false
      let opts := pp.tagAppFns.set opts true
      { sc with opts, isPublic := true }

    let text ← getFileMap
    let (ictx, startPos) ← SyntaxUtils.strLitInputContext str.raw (← getFileName)
    let cctx : Command.Context :=
      { fileName := ← getFileName, fileMap := text, snap? := none, cancelTk? := none }

    let mut cmdState : Command.State := {
      env := ← getEnv,
      maxRecDepth := ← MonadRecDepth.getMaxRecDepth,
      scopes := origScopes,
      auxDeclNGen := .ofPrefix <| mkPrivateName (← getEnv) .anonymous
    }
    let mut pstate := { pos := startPos, recovering := false, leadingStartPos? := none }
    let mut cmds := #[]
    let mut cmdTrees : Array (Option Lean.Elab.InfoTree) := #[]
    let mut cmdMessages : Array MessageLog := #[]

    repeat
      let scope := cmdState.scopes.head!
      let pmctx := {
        env := cmdState.env,
        options := scope.opts,
        currNamespace := scope.currNamespace,
        openDecls := scope.openDecls
      }
      let (cmd, ps', messages) := Parser.parseCommand ictx pmctx pstate cmdState.messages
      cmds := cmds.push cmd
      EmbeddedLeanSyntax.save cmd
      pstate := ps'
      cmdState := { cmdState with messages := messages }

      let savedMsgs := cmdState.messages
      let savedTrees := cmdState.infoState.trees
      cmdState ← withInfoTreeContext
        (mkInfoTree := pure ∘ InfoTree.node (.ofCommandInfo {
          elaborator := `Manual.Meta.lean, stx := cmd
        })) <|
        runCommand (Command.elabCommandTopLevel cmd) cmd cctx cmdState

      let thisTree :=
        match cmdState.infoState.trees.toArray with
        | #[t] => some t
        | #[] => none
        | ts => some (.node (.ofCommandInfo {
            elaborator := `Manual.Meta.lean, stx := cmd
          }) ts.toPArray')
      cmdTrees := cmdTrees.push thisTree
      cmdMessages := cmdMessages.push cmdState.messages
      cmdState := { cmdState with
        messages := savedMsgs ++ cmdState.messages,
        infoState := { cmdState.infoState with trees := savedTrees ++ cmdState.infoState.trees }
      }

      if Parser.isTerminalCommand cmd then break

    let origEnv ← getEnv
    let binderIds ← getBinderIds
    try
      setEnv cmdState.env
      setScopes cmdState.scopes

      for t in cmdState.infoState.trees do
        pushInfoTree (disableUnusedVarLinterInInfoTree t)

      let nonSilentMsgs := cmdState.messages.toArray.filter (!·.isSilent)
      let (hlArr, binderIds') ← highlightManyWithBinderIds binderIds cmds nonSilentMsgs cmdTrees
        (includeUnparsed := true) (startPos? := some startPos)
      setBinderIds binderIds'

      let mut segments := #[]
      for i in [:cmds.size] do
        let thisMsgs := cmdMessages[i]!
        let thisTree := cmdTrees[i]!
        let outputs ← highlightOutputs thisMsgs binderIds #[thisTree]
        segments := segments.push {
          code := hlArr[i]!,
          outputs := (outputs.filter (·.severity == .info)).toArray
        }

      toHighlightedLeanContent config.show segments str
    finally
      let outputs ←
        if config.name.isSome then highlightOutputs cmdState.messages binderIds cmdTrees
        else pure []
      if !config.keep then
        setEnv origEnv
      saveAndReportMessages config.name config.error str cmdState.messages outputs

where
  runCommand (act : Command.CommandElabM Unit) (stx : Syntax)
      (cctx : Command.Context) (cmdState : Command.State) :
      DocElabM Command.State := do
    let (output, cmdState) ←
      match (← liftM <| IO.FS.withIsolatedStreams <| EIO.toIO' <| (act.run cctx).run cmdState) with
      | (output, .error e) => Lean.logError e.toMessageData; pure (output, cmdState)
      | (output, .ok ((), cmdState)) => pure (output, cmdState)

    if output.trimAscii.isEmpty then return cmdState

    let log : MessageData → Command.CommandElabM Unit :=
      if let some tok := firstToken? stx then logInfoAt tok
      else logInfo

    match (← liftM <| EIO.toIO' <| ((log output).run cctx).run cmdState) with
    | .error _ => pure cmdState
    | .ok ((), cmdState) => pure cmdState

/--
Elaborates a Lean code block, showing each command's informational output
(such as `#eval` and `#check` output) directly after that command.
-/
@[code_block]
meta def lean : CodeBlockExpanderOf LeanBlockConfig
  | config, str => do
    if config.show then warnLongLines str
    elabCommandsWithOutput config str toHighlightedLeanBlockWithOutput

@[role Book.lean]
meta def leanInline : RoleExpanderOf LeanInlineConfig :=
  Verso.Genre.Manual.InlineLean.leanInline

end Book
