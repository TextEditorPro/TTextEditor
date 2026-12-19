{$WARN WIDECHAR_REDUCED OFF}
unit FMX.TextEditor.Highlighter;

interface

uses
  System.Classes, System.Generics.Collections, System.SysUtils, FMX.Controls, FMX.TextEditor.CodeFolding.Regions,
  FMX.TextEditor.Consts, FMX.TextEditor.Highlighter.Attributes, FMX.TextEditor.Highlighter.Colors,
  FMX.TextEditor.Highlighter.Comments, FMX.TextEditor.Highlighter.Rules, FMX.TextEditor.Highlighter.Token, FMX.TextEditor.Lines,
  FMX.TextEditor.SkipRegions, FMX.TextEditor.Types;

type
  TTextEditorHighlighter = class(TPersistent)
  strict private
    FAllDelimiters: TTextEditorCharSet;
    FAttributes: TStringList;
    FBeforePrepare: TTextEditorHighlighterPrepare;
    FBeginningOfLine: Boolean;
    FBreakTokenOnCharsetChange: Boolean;
    FBythonPreprocessor: Boolean;
    FChanged: Boolean;
    FCodeFoldingRangeCount: Integer;
    FCodeFoldingRegions: TTextEditorCodeFoldingRegions;
    FCodeFoldingVoidElements: TStringList;
    FColors: TTextEditorHighlighterColors;
    FComments: TTextEditorHighlighterComments;
    FCompletionProposalSkipRegions: TTextEditorSkipRegions;
    FEditor: TControl;
    FEncoded: Boolean;
    FEndOfLine: Boolean;
    FExcludedWordBreakCharacters: TTextEditorCharSet;
    FFoldCloseKeyChars: TTextEditorCharSet;
    FFoldKeyChars: TTextEditorCharSet;
    FFoldOpenKeyChars: TTextEditorCharSet;
    FFoldTags: Boolean;
    FIsSharedCloseFound: Boolean;
    FJSON: TStrings;
    FKeywordImages: TDictionary<string, TTextEditorKeywordImageKind>;
    FLine: PChar;
    FLines: TTextEditorLines;
    FLoaded: Boolean;
    FLoading: Boolean;
    FMainRules: TTextEditorRange;
    FMatchingPairHighlight: Boolean;
    FMatchingPairs: TList;
    FMaxLengthOfContinuousString: Integer;
    FName: string;
    FNestedComments: Boolean;
    FNestedRangeDepth: Integer;
    FOptions: TTextEditorHighlighterOptions;
    FPreviousEndOfLine: Boolean;
    FRange: TTextEditorRange;
    FRightToLeftToken: Boolean;
    FRunPosition: Integer;
    FSample: string;
    FSkipCloseKeyChars: TTextEditorCharSet;
    FSkipOpenKeyChars: TTextEditorCharSet;
    FSkipWhitespace: Boolean;
    FTemporaryTokens: TList;
    FToken: TTextEditorToken;
    FTokenPosition: Integer;
    function GetLoad: TFileName;
    function IsJSONStored: Boolean;
    procedure AddAllAttributes(const ARange: TTextEditorRange);
    procedure AddKeywords(const AKeywords: TStringList);
    procedure FreeTemporaryTokens;
    procedure ReadEncodedJSON(AReader: TReader);
    procedure SetJSON(const AValue: TStrings);
    procedure SetLoad(const AFileName: TFileName);
    procedure UpdateAttributes(const ARange: TTextEditorRange; const AParentRange: TTextEditorRange); overload;
    procedure WriteEncodedJSON(AWriter: TWriter);
  protected
    function GetAttribute(const AIndex: Integer): TTextEditorHighlighterAttribute;
    procedure AddAttribute(const AHighlighterAttribute: TTextEditorHighlighterAttribute);
    procedure DefineProperties(AFiler: TFiler); override;
    procedure Prepare;
    procedure Reset;
    procedure SetCodeFoldingRangeCount(const AValue: Integer);
  public
    constructor Create(AOwner: TControl);
    destructor Destroy; override;
    class function DecodeText(const AText: string): string;
    class function EncodeText(const AText: string): string;
    function InCodeFoldingVoidElements(const AName: string): Boolean;
    function RangeAttribute: TTextEditorHighlighterAttribute;
    function TokenAttribute: TTextEditorHighlighterAttribute;
    function TokenLength: Integer;
    function TokenType: TTextEditorRangeType;
    procedure AddKeyChar(const AKeyCharType: TTextEditorKeyCharType; const AChar: Char);
    procedure Assign(ASource: TPersistent); override;
    procedure Clear;
    procedure CreateCodeFoldingVoidElements;
    procedure GetKeywords(var AStringList: TStringList);
    procedure GetToken(var AResult: string);
    procedure LoadFromFile(const AFileName: string);
    procedure LoadFromJSON;
    procedure LoadFromStream(const AStream: TStream; const AName: string = '');
    procedure Next;
    procedure NextToEndOfLine;
    procedure PrepareYAMLHighlighter;
    procedure ResetRange;
    procedure SetLine(const AValue: string);
    procedure SetOption(const AOption: TTextEditorHighlighterOption; const AEnabled: Boolean);
    procedure SetRange(const AValue: Pointer);
    procedure UpdateAttributes; overload;
    property Attribute[const AIndex: Integer]: TTextEditorHighlighterAttribute read GetAttribute;
    property Attributes: TStringList read FAttributes;
    property BeforePrepare: TTextEditorHighlighterPrepare read FBeforePrepare write FBeforePrepare;
    property BreakTokenOnCharsetChange: Boolean read FBreakTokenOnCharsetChange write FBreakTokenOnCharsetChange default True;
    property BythonPreprocessor: Boolean read FBythonPreprocessor write FBythonPreprocessor default False;
    property Changed: Boolean read FChanged write FChanged default False;
    property CodeFoldingRangeCount: Integer read FCodeFoldingRangeCount write SetCodeFoldingRangeCount;
    property CodeFoldingRegions: TTextEditorCodeFoldingRegions read FCodeFoldingRegions write FCodeFoldingRegions;
    property CodeFoldingVoidElements: TStringList read FCodeFoldingVoidElements write FCodeFoldingVoidElements;
    property Colors: TTextEditorHighlighterColors read FColors write FColors;
    property Comments: TTextEditorHighlighterComments read FComments write FComments;
    property CompletionProposalSkipRegions: TTextEditorSkipRegions read FCompletionProposalSkipRegions write FCompletionProposalSkipRegions;
    property Editor: TControl read FEditor;
    property EndOfLine: Boolean read FEndOfLine;
    property ExcludedWordBreakCharacters: TTextEditorCharSet read FExcludedWordBreakCharacters write FExcludedWordBreakCharacters;
    property FoldCloseKeyChars: TTextEditorCharSet read FFoldCloseKeyChars write FFoldCloseKeyChars;
    property FoldKeyChars: TTextEditorCharSet read FFoldKeyChars write FFoldKeyChars;
    property FoldOpenKeyChars: TTextEditorCharSet read FFoldOpenKeyChars write FFoldOpenKeyChars;
    property FoldTags: Boolean read FFoldTags write FFoldTags default False;
    property IsSharedCloseFound: Boolean read FIsSharedCloseFound write FIsSharedCloseFound;
    property KeywordImages: TDictionary<string, TTextEditorKeywordImageKind> read FKeywordImages;
    property Lines: TTextEditorLines read FLines write FLines;
    property Loaded: Boolean read FLoaded write FLoaded;
    property Loading: Boolean read FLoading write FLoading;
    property MainRules: TTextEditorRange read FMainRules;
    property MatchingPairHighlight: Boolean read FMatchingPairHighlight write FMatchingPairHighlight default True;
    property MatchingPairs: TList read FMatchingPairs write FMatchingPairs;
    property MaxLengthOfContinuousString: Integer read FMaxLengthOfContinuousString write FMaxLengthOfContinuousString default 500;
    property Name: string read FName write FName;
    property NestedComments: Boolean read FNestedComments write FNestedComments;
    property NestedRangeDepth: Integer read FNestedRangeDepth write FNestedRangeDepth;
    property Options: TTextEditorHighlighterOptions read FOptions write FOptions;
    property Range: TTextEditorRange read FRange;
    property RightToLeftToken: Boolean read FRightToLeftToken write FRightToLeftToken;
    property Sample: string read FSample write FSample;
    property SkipCloseKeyChars: TTextEditorCharSet read FSkipCloseKeyChars write FSkipCloseKeyChars;
    property SkipOpenKeyChars: TTextEditorCharSet read FSkipOpenKeyChars write FSkipOpenKeyChars;
    property TokenPosition: Integer read FTokenPosition;
  published
    property Encoded: Boolean read FEncoded write FEncoded default False;
    property JSON: TStrings read FJSON write SetJSON stored IsJSONStored;
    property Load: TFileName read GetLoad write SetLoad stored False;
  end;

  TTextEditorTheme = class(TPersistent)
  strict private
    FHighlighter: TTextEditorHighlighter;
    function GetLoad: TFileName;
    function GetSave: TFileName;
    procedure SetLoad(const AFileName: TFileName);
    procedure SetSave(const AFileName: TFileName);
  public
    constructor Create(const AHighlighter: TTextEditorHighlighter); overload;
  published
    property Load: TFileName read GetLoad write SetLoad stored False;
    property Save: TFileName read GetSave write SetSave stored False;
  end;

implementation

uses
  System.NetEncoding, System.Types, System.ZLib, FMX.TextEditor, FMX.TextEditor.Highlighter.Import.JSON,
  FMX.TextEditor.Language, FMX.TextEditor.Utils;

{ TTextEditorHighlighter }

constructor TTextEditorHighlighter.Create(AOwner: TControl);
begin
  inherited Create;

  FAllDelimiters := TCharacterSets.DefaultDelimiters + TCharacterSets.AbsoluteDelimiters;
  FBeginningOfLine := True;
  FBreakTokenOnCharsetChange := True;
  FChanged := False;
  FCodeFoldingRangeCount := 0;
  FEditor := AOwner;
  FEncoded := False;
  FEndOfLine := False;
  FExcludedWordBreakCharacters := [];
  FLoaded := False;
  FLoading := False;
  FMaxLengthOfContinuousString := 500;
  FPreviousEndOfLine := False;
  FRightToLeftToken := False;

  FAttributes := TStringList.Create;
  FAttributes.Duplicates := dupIgnore;
  FAttributes.Sorted := False;

  FColors := TTextEditorHighlighterColors.Create(Self);

  FComments := TTextEditorHighlighterComments.Create;

  FCompletionProposalSkipRegions := TTextEditorSkipRegions.Create(TTextEditorSkipRegionItem);

  FJSON := TStringList.Create;
  FJSON.TrailingLineBreak := False;

  FMainRules := TTextEditorRange.Create;
  FMainRules.Parent := FMainRules;

  FRange := MainRules;

  FKeywordImages := TDictionary<string, TTextEditorKeywordImageKind>.Create;
  FMatchingPairs := TList.Create;
  FTemporaryTokens := TList.Create;
end;

destructor TTextEditorHighlighter.Destroy;
begin
  Clear;

  FComments.Free;
  FMainRules.Free;
  FAttributes.Free;
  FCompletionProposalSkipRegions.Free;
  FKeywordImages.Free;
  FMatchingPairs.Free;
  FColors.Free;

  FreeTemporaryTokens;

  FTemporaryTokens.Free;
  FJSON.Free;

  inherited Destroy;
end;

procedure TTextEditorHighlighter.AddKeyChar(const AKeyCharType: TTextEditorKeyCharType; const AChar: Char);
begin
  case AKeyCharType of
    ctFoldOpen:
      begin
        FFoldOpenKeyChars := FFoldOpenKeyChars + [AChar];
        FFoldKeyChars := FFoldKeyChars + [AChar];
      end;
    ctFoldClose:
      begin
        FFoldCloseKeyChars := FFoldCloseKeyChars + [AChar];
        FFoldKeyChars := FFoldKeyChars + [AChar];
      end;
    ctSkipOpen:
      FSkipOpenKeyChars := FSkipOpenKeyChars + [AChar];
    ctSkipClose:
      FSkipCloseKeyChars := FSkipCloseKeyChars + [AChar];
  end;
end;

procedure TTextEditorHighlighter.AddKeywords(const AKeywords: TStringList);
var
  LKeyList: TTextEditorKeyList;
begin
  LKeyList := TTextEditorKeyList.Create;

  LKeyList.TokenType := ttReservedWord;

  for var LIndex := 0 to AKeywords.Count - 1 do
    LKeyList.KeyList.Add(Trim(AKeywords[LIndex]));

  LKeyList.Attribute.Element := 'ReservedWord';
  LKeyList.Attribute.ParentForeground := False;
  LKeyList.Attribute.ParentBackground := True;

  FMainRules.AddKeyList(LKeyList);
end;

procedure TTextEditorHighlighter.Assign(ASource: TPersistent);
begin
  if Assigned(ASource) and (ASource is TTextEditorHighlighter) then
  with ASource as TTextEditorHighlighter do
  begin
    Self.FEncoded := FEncoded;
    Self.FJSON.Assign(FJSON);
  end
  else
    inherited Assign(ASource);
end;

function TTextEditorHighlighter.InCodeFoldingVoidElements(const AName: string): Boolean;
begin
  Result := False;

  if Assigned(FCodeFoldingVoidElements) and (FCodeFoldingVoidElements.Count > 0) then
    Result := FCodeFoldingVoidElements.IndexOf(AName) <> -1;
end;

procedure TTextEditorHighlighter.AddAllAttributes(const ARange: TTextEditorRange);
begin
  AddAttribute(ARange.Attribute);

  for var LIndex := 0 to ARange.KeyListCount - 1 do
    AddAttribute(ARange.KeyList[LIndex].Attribute);

  for var LIndex := 0 to ARange.SetCount - 1 do
    AddAttribute(ARange.Sets[LIndex].Attribute);

  for var LIndex := 0 to ARange.RangeCount - 1 do
    AddAllAttributes(ARange.Ranges[LIndex]);
end;

procedure TTextEditorHighlighter.SetLine(const AValue: string);
begin
  if hoExecuteBeforePrepare in Options then
  begin
    if Assigned(FBeforePrepare) then
      FBeforePrepare;

    Prepare;
  end
  else
  if Assigned(FRange) and not FRange.Prepared then
    Prepare;

  FLine := PChar(AValue);
  FRunPosition := 0;
  FTokenPosition := 0;
  FEndOfLine := False;
  FBeginningOfLine := True;
  FPreviousEndOfLine := False;
  FRightToLeftToken := False;
  FToken := nil;

  Next;
end;

procedure TTextEditorHighlighter.SetJSON(const AValue: TStrings);
begin
  FJSON.Assign(AValue);
end;

procedure TTextEditorHighlighter.SetLoad(const AFileName: TFileName);
var
  LFileStream: TFileStream;
begin
  LFileStream := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
  try
    FJSON.LoadFromStream(LFileStream);
  finally
    LFileStream.Free;
  end;
end;

class function TTextEditorHighlighter.EncodeText(const AText: string): string;
var
  LCompressed: TBytes;
begin
  ZCompress(TEncoding.UTF8.GetBytes(AText), LCompressed);

  var LBase64 := TBase64Encoding.Create(0);
  try
    Result := LBase64.EncodeBytesToString(LCompressed);
  finally
    LBase64.Free;
  end;
end;

class function TTextEditorHighlighter.DecodeText(const AText: string): string;
var
  LBytes, LDecompressed: TBytes;
begin
  var LBase64 := TBase64Encoding.Create(0);
  try
    LBytes := LBase64.DecodeStringToBytes(Trim(AText));
  finally
    LBase64.Free;
  end;

  ZDecompress(LBytes, LDecompressed);

  Result := TEncoding.UTF8.GetString(LDecompressed);
end;

function TTextEditorHighlighter.IsJSONStored: Boolean;
begin
  Result := not FEncoded;
end;

procedure TTextEditorHighlighter.DefineProperties(AFiler: TFiler);
begin
  inherited DefineProperties(AFiler);

  AFiler.DefineProperty('EncodedJSON', ReadEncodedJSON, WriteEncodedJSON, FEncoded and (FJSON.Count > 0));
end;

procedure TTextEditorHighlighter.ReadEncodedJSON(AReader: TReader);
begin
  FJSON.Text := DecodeText(AReader.ReadString);
end;

procedure TTextEditorHighlighter.WriteEncodedJSON(AWriter: TWriter);
begin
  AWriter.WriteString(EncodeText(FJSON.Text));
end;

procedure TTextEditorHighlighter.FreeTemporaryTokens;
var
  LToken: TTextEditorToken;
begin
  for var LIndex := 0 to FTemporaryTokens.Count - 1 do
  begin
    LToken := TTextEditorToken(FTemporaryTokens[LIndex]);

    FreeAndNil(LToken);
  end;

  FTemporaryTokens.Clear;
end;

procedure TTextEditorHighlighter.Next;
var
  LChar: Char;
  LKeyword: PChar;
  LPosition: Integer;
  LCloseParent: Boolean;
  LParser: TTextEditorAbstractParser;
  LDelimiters: TTextEditorCharSet;
  LStartPosition: Integer;
begin
  FreeTemporaryTokens;

  if FPreviousEndOfLine then
  begin
    while Assigned(FRange) and (FRange.CloseOnEndOfLine or FRange.CloseOnTerm) do
      FRange := FRange.Parent;

    FEndOfLine := True;
    Exit;
  end;

  if Assigned(FRange) and (FRange.AlternativeCloseArrayCount > 0) then
  for var LIndex := 0 to FRange.AlternativeCloseArrayCount - 1 do
  begin
    LKeyword := PChar(FRange.AlternativeCloseArray[LIndex]);
    LPosition := FRunPosition;

    while True do
    begin
      LChar := FLine[LPosition];

      if (LChar = TControlCharacters.Null) or (LChar <> LKeyword^) then
        Break;

      Inc(LKeyword);
      Inc(LPosition);
    end;

    if LKeyword^ = TControlCharacters.Null then
    begin
      FRange := FRange.Parent;
      Break;
    end;
  end;

  FTokenPosition := FRunPosition;

  if Assigned(FRange) then
  begin
    LCloseParent := FRange.CloseParent;

    LChar := FLine[FRunPosition];

    if not FSkipWhitespace and FRange.CloseOnTerm and (LChar in FRange.Delimiters) and
      not (FRange.SkipWhitespace and (LChar in TCharacterSets.AbsoluteDelimiters)) or FRange.CloseOnAnyTerm then
    begin
      FRange := FRange.Parent;

      if Assigned(FRange) and LCloseParent then
        FRange := FRange.Parent;
    end;

    if Ord(LChar) <= TCharacters.AnsiCharHigh then
      LParser := FRange.SymbolList[AnsiChar(FRange.CaseFunct(LChar))]
    else
    begin
      LParser := FRange.FindWideParser(LChar);

      if not Assigned(LParser) then
      case LChar of
        { Turkish special characters }
        'ç', 'Ç':
           LParser := FRange.SymbolList['C'];
        'ı', 'İ':
           LParser := FRange.SymbolList['I'];
        'ş', 'Ş':
           LParser := FRange.SymbolList['S'];
        'ğ', 'Ğ':
           LParser := FRange.SymbolList['G'];
      else
        LParser := FRange.SymbolList['a'];
      end;
    end;

    FRightToLeftToken := False;

    if not Assigned(LParser) then
      Inc(FRunPosition)
    else
    if not LParser.GetToken(FRange, FLine, FRunPosition, FToken) then
    begin
      FToken := FRange.DefaultToken;
      FSkipWhitespace := False;

      if IsRightToLeftCharacter(LChar, False) then
      begin
        FRightToLeftToken := True;

        while IsRightToLeftCharacter(FLine[FRunPosition]) do
          Inc(FRunPosition);

        while (FRunPosition > 1) and (FLine[FRunPosition - 1] in [TControlCharacters.Tab, TCharacters.Space]) do
          Dec(FRunPosition);
      end
      else
      begin
        LDelimiters := if FRange.UseDelimitersForText then FRange.Delimiters + [TControlCharacters.Null] else FAllDelimiters;
        LStartPosition := FRunPosition;

        if (FRunPosition > 0) and (FLine[FRunPosition - 1] > TControlCharacters.UnitSeparator) then
        while FRunPosition - LStartPosition < FMaxLengthOfContinuousString do
        begin
          LChar := FLine[FRunPosition];

          if (LChar in LDelimiters) or (LChar <= TControlCharacters.UnitSeparator) or FBreakTokenOnCharsetChange and
             ((Ord(FLine[FRunPosition - 1]) <= TCharacters.AnsiCharHigh) <> (Ord(LChar) <= TCharacters.AnsiCharHigh)) then
            Break;

          Inc(FRunPosition);
        end;

        if FRange.HighlightMethodCalls and (FRunPosition > FTokenPosition) and
          ((FLine[FTokenPosition] in ['A'..'Z', 'a'..'z', '_']) or (Ord(FLine[FTokenPosition]) > TCharacters.AnsiCharHigh)) then
        begin
          LPosition := FRunPosition;

          while FLine[LPosition] in [TCharacters.Space, TControlCharacters.Tab] do
            Inc(LPosition);

          if FLine[LPosition] = '(' then
            FToken := FRange.MethodCallToken;
        end;
      end;
    end
    else
    if FRange.ClosingToken = FToken then
    begin
      if FRange.Nested and (FNestedRangeDepth > 0) then
        Dec(FNestedRangeDepth)
      else
        FRange := FRange.Parent;
    end
    else
    if Assigned(FToken) and Assigned(FToken.OpenRule) and (FToken.OpenRule is TTextEditorRange) then
    begin
      if (FToken.OpenRule = FRange) and FRange.Nested then
        Inc(FNestedRangeDepth)
      else
      begin
        FRange := TTextEditorRange(FToken.OpenRule);
        FRange.ClosingToken := FToken.ClosingToken;
        FSkipWhitespace := FRange.SkipWhitespaceOnce;

        if FRange.Nested then
          FNestedRangeDepth := 0;

        if FRange.AllowedCharacters <> [] then
        begin
          while FLine[FRunPosition] in FRange.AllowedCharacters do
            Inc(FRunPosition);

          FRange := FRange.Parent;
        end
        else
        if FRange.OpenBeginningOfLine and not FBeginningOfLine or
          FRange.OpenEndOfLine and (FLine[FRunPosition] <> TControlCharacters.Null) then
        begin
          FRange := FRange.Parent;
          FToken := FRange.DefaultToken;
        end;
      end;
    end;

    if Assigned(FToken) and FToken.Temporary then
      FTemporaryTokens.Add(FToken);
  end
  else
  if FLine <> '' then
    Inc(FRunPosition);

  if FBeginningOfLine and (FRunPosition >= 1) and not (FLine[FRunPosition - 1] in TCharacterSets.AbsoluteDelimiters) then
    FBeginningOfLine := False;

  if FLine[FRunPosition] = TControlCharacters.Null then
    FPreviousEndOfLine := True;
end;

function TTextEditorHighlighter.RangeAttribute: TTextEditorHighlighterAttribute;
begin
  Result := nil;

  if Assigned(FRange) then
    Result := FRange.Attribute;
end;

function TTextEditorHighlighter.TokenAttribute: TTextEditorHighlighterAttribute;
begin
  Result := if Assigned(FToken) then FToken.Attribute else nil;
end;

procedure TTextEditorHighlighter.ResetRange;
begin
  FRange := MainRules;
  FNestedRangeDepth := 0;
end;

procedure TTextEditorHighlighter.SetCodeFoldingRangeCount(const AValue: Integer);
begin
  if FCodeFoldingRangeCount <> AValue then
  begin
    SetLength(FCodeFoldingRegions, AValue);
    FCodeFoldingRangeCount := AValue;
  end;
end;

procedure TTextEditorHighlighter.SetRange(const AValue: Pointer);
begin
  FRange := TTextEditorRange(AValue);

  FNestedRangeDepth := 0;
end;

procedure TTextEditorHighlighter.GetKeywords(var AStringList: TStringList);
var
  LKeyList: TTextEditorKeyList;
begin
  if not Assigned(AStringList) then
    Exit;

  AStringList.BeginUpdate;

  for var LIndex := 0 to FMainRules.KeyListCount - 1 do
  begin
    LKeyList := FMainRules.KeyList[LIndex];

    for var LIndex2 := 0 to LKeyList.KeyList.Count - 1 do
      AStringList.Add(LKeyList.KeyList[LIndex2]);
  end;

  AStringList.EndUpdate;
end;

function TTextEditorHighlighter.GetLoad: TFileName;
begin
  Result := STextEditorHighlighterLoadFromFile;
end;

procedure TTextEditorHighlighter.GetToken(var AResult: string);
var
  LLength: Integer;
begin
  LLength := FRunPosition - FTokenPosition;

  SetString(AResult, FLine + FTokenPosition, LLength);
end;

procedure TTextEditorHighlighter.Reset;
begin
  MainRules.Reset;
end;

function TTextEditorHighlighter.TokenType: TTextEditorRangeType;
var
  LTokenType: TTextEditorRangeType;
  LToken: string;
  LRangeKeyList: TTextEditorKeyList;
begin
  Result := ttUnspecified;

  if not Assigned(FRange) then
    Exit;

  LTokenType := FRange.TokenType;

  if LTokenType <> ttUnspecified then
    Result := LTokenType
  else
  { keyword token type }
  begin
    GetToken(LToken);

    for var LIndex := 0 to FRange.KeyListCount - 1 do
    begin
      LRangeKeyList := FRange.KeyList[LIndex];

      if LRangeKeyList.KeyList.IndexOf(LToken) <> -1 then
        Exit(LRangeKeyList.TokenType);
    end;
  end;
end;

procedure TTextEditorHighlighter.Clear;
var
  LEditor: TCustomTextEditor;
begin
  FBythonPreprocessor := False;
  FFoldTags := False;
  FMatchingPairHighlight := True;
  FNestedComments := False;
  FNestedRangeDepth := 0;
  FFoldKeyChars := [#0];
  FFoldOpenKeyChars := [];
  FFoldCloseKeyChars := [];
  FSkipOpenKeyChars := [];
  FSkipCloseKeyChars := [];
  FAttributes.Clear;
  FMainRules.Clear;
  FComments.Clear;
  FCompletionProposalSkipRegions.Clear;

  for var LIndex := FMatchingPairs.Count - 1 downto 0 do
    Dispose(PTextEditorMatchingPairToken(FMatchingPairs.Items[LIndex]));

  FMatchingPairs.Clear;
  FKeywordImages.Clear;

  for var LIndex := FCodeFoldingRangeCount - 1 downto 0 do
  begin
    FCodeFoldingRegions[LIndex].Free;
    FCodeFoldingRegions[LIndex] := nil;
  end;

  SetLength(FCodeFoldingRegions, 0);

  CodeFoldingRangeCount := 0;

  LEditor := FEditor as TCustomTextEditor;

  LEditor.ClearMatchingPair;
  LEditor.ClearHighlightLine;

  if Assigned(FCodeFoldingVoidElements) then
    FreeAndNil(FCodeFoldingVoidElements);
end;

procedure TTextEditorHighlighter.CreateCodeFoldingVoidElements;
begin
  if not Assigned(FCodeFoldingVoidElements) then
  begin
    FCodeFoldingVoidElements := TStringList.Create;
    FCodeFoldingVoidElements.Sorted := True;
  end;
end;

procedure TTextEditorHighlighter.Prepare;
begin
  FAttributes.Clear;

  AddAllAttributes(MainRules);

  FMainRules.Reset;
  FMainRules.Prepare;
end;

procedure TTextEditorHighlighter.UpdateAttributes(const ARange: TTextEditorRange; const AParentRange: TTextEditorRange);

  procedure SetAttributes(const AAttribute: TTextEditorHighlighterAttribute; const AParentRange: TTextEditorRange);
  var
    LElement: TTextEditorHighlighterElement;
  begin
    FColors.Elements.TryGetValue(AAttribute.Element, LElement);

    AAttribute.Background :=
      if AAttribute.ParentBackground and Assigned(AParentRange) then
        AParentRange.Attribute.Background
      else
        LElement.Background;

    AAttribute.Foreground :=
      if AAttribute.ParentForeground and Assigned(AParentRange) then
        AParentRange.Attribute.Foreground
      else
        LElement.Foreground;

    AAttribute.FontStyles := LElement.FontStyles;
  end;

begin
  SetAttributes(ARange.Attribute, AParentRange);
  SetAttributes(ARange.MethodCallAttribute, ARange);

  for var LIndex := 0 to ARange.KeyListCount - 1 do
    SetAttributes(ARange.KeyList[LIndex].Attribute, ARange);

  for var LIndex := 0 to ARange.SetCount - 1 do
    SetAttributes(ARange.Sets[LIndex].Attribute, ARange);

  for var LIndex := 0 to ARange.RangeCount - 1 do
    UpdateAttributes(ARange.Ranges[LIndex], ARange);
end;

procedure TTextEditorHighlighter.UpdateAttributes;
begin
  UpdateAttributes(MainRules, nil);
end;

procedure TTextEditorHighlighter.PrepareYAMLHighlighter;
var
  LKeyList: TTextEditorKeyList;
  LPText, LPStart: PChar;
  LTextLine: string;
  LKeyWord: string;
  LInside: Boolean;
begin
  if Assigned(FLines) then
  begin
    { Parse keywords from text }
    MainRules.ClearReservedWords;

    LKeyList := TTextEditorKeyList.Create;
    try
      LKeyList.TokenType := ttReservedWord;
      LKeyList.Attribute.Element := 'ReservedWord';
      LKeyList.Attribute.ParentBackground := True;
      LKeyList.Attribute.ParentForeground := False;

      for var LLine := FLines.Count - 1 downto 0 do
      begin
        LTextLine := FLines[LLine];

        LPText := PChar(LTextLine);
        LPStart := LPText;
        Inc(LPText, LTextLine.Length);
        LInside := False;

        while LPText > LPStart do
        begin
          if (LPText^ = '"') or (LPText^ = '`') and ((LPText - 1)^ = '`') then
            LInside := not LInside;

          if not LInside and (LPText^ = ':') then
          begin
            Dec(LPText);
            { Space or tab characters }
            LKeyWord := ':';

            while (LPText >= LPStart) and (LPText^ in [TCharacters.Space, TControlCharacters.Tab]) do
            begin
              LKeyWord := LPText^ + LKeyWord;
              Dec(LPText);
            end;

            { Keyword }
            while (LPText >= LPStart) and not (LPText^ in [TCharacters.Space, TControlCharacters.Tab, '{', '(']) do
            begin
              LKeyWord := LPText^ + LKeyWord;
              Dec(LPText);
            end;

            if FMX.TextEditor.Utils.Trim(LKeyWord) <> ':' then
              LKeyList.KeyList.Add(LKeyWord);
          end;

          Dec(LPText);
        end;
      end;
    finally
      if LKeyList.KeyList.Count > 0 then
      begin
        MainRules.AddKeyList(LKeyList);
        UpdateAttributes;
      end
      else
        LKeyList.Free;

      SetOption(hoExecuteBeforePrepare, False);
    end;
  end;
end;

procedure TTextEditorHighlighter.LoadFromFile(const AFileName: string);
var
  LFileStream: TFileStream;
begin
  FName := ChangeFileExt(ExtractFileName(AFileName), '');

  LFileStream := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
  try
    LoadFromStream(LFileStream);
  finally
    LFileStream.Free;
  end;
end;

procedure TTextEditorHighlighter.LoadFromJSON;
var
  LStringStream: TStringStream;
begin
  if Assigned(FJSON) and FJSON.Text.Trim.IsEmpty then
    Exit;

  LStringStream := TStringStream.Create;
  try
    FJSON.SaveToStream(LStringStream);
    LoadFromStream(LStringStream);
  finally
    LStringStream.Free;
  end;
end;

procedure TTextEditorHighlighter.LoadFromStream(const AStream: TStream; const AName: string = '');
var
  LEditor: TCustomTextEditor;
  LEditorIsEmpty: Boolean;
  LKeywords: TStringList;
begin
  LEditor := FEditor as TCustomTextEditor;
  LEditorIsEmpty := LEditor.Text.IsEmpty;

  LEditor.ClearCodeFolding;

  FName := AName;
  FLoaded := False;
  FLoading := True;

  AStream.Position := 0;

  with TTextEditorHighlighterImportJSON.Create(Self) do
  try
    ImportFromStream(AStream);
  finally
    Free;
  end;

  if Assigned(LEditor.OnAdditionalKeywords) then
  begin
    LKeywords := TStringList.Create;
    try
      LEditor.OnAdditionalKeywords(LEditor, FName, LKeywords);

      if not Trim(LKeywords.Text).IsEmpty then
        AddKeywords(LKeywords);
    finally
      LKeywords.Free;
    end;
  end;

  UpdateAttributes;

  if Assigned(FBeforePrepare) then
    SetOption(hoExecuteBeforePrepare, True);

  FLoading := False;

  if not LEditorIsEmpty then
  begin
    LEditor.RescanHighlighterRanges;
    LEditor.InitCodeFolding;
  end;

  FLoaded := True;
end;

function TTextEditorHighlighter.GetAttribute(const AIndex: Integer): TTextEditorHighlighterAttribute;
begin
  Result := nil;

  if (AIndex >= 0) and (AIndex < FAttributes.Count) then
    Result := TTextEditorHighlighterAttribute(FAttributes.Objects[AIndex]);
end;

procedure TTextEditorHighlighter.AddAttribute(const AHighlighterAttribute: TTextEditorHighlighterAttribute);
begin
  FAttributes.AddObject(AHighlighterAttribute.Name, AHighlighterAttribute);
end;

procedure TTextEditorHighlighter.SetOption(const AOption: TTextEditorHighlighterOption; const AEnabled: Boolean);
begin
  if AEnabled then
    Options := Options + [AOption]
  else
    Options := Options - [AOption];
end;

procedure TTextEditorHighlighter.NextToEndOfLine;
begin
  while not FEndOfLine do
    Next;
end;

function TTextEditorHighlighter.TokenLength: Integer;
begin
  Result := FRunPosition - FTokenPosition;
end;

{ TTextEditorTheme }

constructor TTextEditorTheme.Create(const AHighlighter: TTextEditorHighlighter);
begin
  inherited Create;

  FHighlighter := AHighlighter;
end;

function TTextEditorTheme.GetLoad: TFileName;
begin
  Result := STextEditorThemeLoadFromFile;
end;

function TTextEditorTheme.GetSave: TFileName;
begin
  Result := STextEditorThemeSaveToFile;
end;

procedure TTextEditorTheme.SetLoad(const AFileName: TFileName);
begin
  if Assigned(FHighlighter) then
    FHighlighter.Colors.LoadFromFile(AFileName);
end;

procedure TTextEditorTheme.SetSave(const AFileName: TFileName);
begin
  if Assigned(FHighlighter) then
    FHighlighter.Colors.SaveToFile(AFileName);
end;

end.
