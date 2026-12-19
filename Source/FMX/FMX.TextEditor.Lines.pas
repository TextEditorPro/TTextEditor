{$WARN WIDECHAR_REDUCED OFF}
unit FMX.TextEditor.Lines;

{$I FMX.TextEditor.Defines.inc}

interface

uses
  System.Classes, System.SysUtils, FMX.TextEditor.Consts, FMX.TextEditor.Types, FMX.TextEditor.Utils;

const
  TEXT_EDITOR_STRING_RECORD_SIZE = SizeOf(TTextEditorStringRecord);
  TEXT_EDITOR_MAX_STRING_COUNT = MaxInt div TEXT_EDITOR_STRING_RECORD_SIZE;

type
  TTextEditorLines = class;
  TTextEditorStringListSortCompare = function(const AList: TTextEditorLines; const ALeft, ARight: Integer): Integer;

  PEditorStringRecordItems = ^TTextEditorStringRecordItems;
  TTextEditorStringRecordItems = array [0 .. TEXT_EDITOR_MAX_STRING_COUNT - 1] of TTextEditorStringRecord;

  TTextEditorLines = class(TObject)
  strict private
    FBufferSize: Integer;
    FCapacity: Integer;
    FColumns: Boolean;
    FCount: Integer;
    FEncoding: System.SysUtils.TEncoding;
    FIndexOfLongestLine: Integer;
    FItems: PEditorStringRecordItems;
    FLengthOfLongestLine: Integer;
    FLineBreak: TTextEditorLineBreak;
    FLoadingCancelled: Boolean;
    FLongestLineNeedsUpdate: Boolean;
    FOnAfterSetText: TNotifyEvent;
    FOnBeforePutted: TStringListChangeEvent;
    FOnBeforeSetText: TNotifyEvent;
    FOnChange: TNotifyEvent;
    FOnChanging: TNotifyEvent;
    FOnCleared: TNotifyEvent;
    FOnDeleted: TStringListChangeEvent;
    FOnInserted: TStringListChangeEvent;
    FOnPutted: TStringListChangeEvent;
    FOwner: TObject;
    FPaintProgress: TNotifyEvent;
    FProgressPosition: Byte;
    FProgressStep: Int64;
    FProgressType: TTextEditorProgressType;
    FSavingToStream: Boolean;
    FShowProgress: Boolean;
    FSortOptions: TTextEditorSortOptions;
    FStreaming: Boolean;
    FTabWidth: Integer;
    FTextLength: Integer;
    FTrailingLineBreak: Boolean;
    FTrimTrailingSpaces: Boolean;
    FUnknownCharHigh: Byte;
    FUnknownCharsVisible: Boolean;
    FUpdateCount: Integer;
    function ExpandString(const AIndex: Integer): string;
    function GetCommaText: string;
    function GetEncoding(const AStream: TStream; const AEncoding: System.SysUtils.TEncoding): System.SysUtils.TEncoding;
    function GetExpandedString(const AIndex: Integer): string;
    function GetExpandedStringLength(const AIndex: Integer): Integer;
    function GetFlags(const AIndex: Integer): TTextEditorStringFlags; inline;
    function GetLineBreakFromFlags(const AFlags: TTextEditorStringFlags): string; inline;
    function GetLineState(const AIndex: Integer): TTextEditorLineState;
    function GetPartialTextLength(const AStart, AEnd: Integer): Integer;
    function GetPartialTextStr(const AStart, AEnd: Integer): string;
    function GetRanges(const AIndex: Integer): TTextEditorLinesRange;
    function GetTextLines(const AIndex: Integer): string; inline;
    function IsValidIndex(const AIndex: Integer): Boolean; inline;
    procedure Grow;
    procedure InvalidateTextCache; inline;
    procedure LoadFirstRows(const AStream: TStream; const AStringList: TStringList; const ARows: Integer; const AEncoding: System.SysUtils.TEncoding);
    procedure LoadLastRows(const AStream: TStream; const AStringList: TStringList; const ARows: Integer; const AEncoding: System.SysUtils.TEncoding);
    procedure QuickSort(const ALeft, ARight: Integer; const ACompare: TTextEditorStringListSortCompare);
    procedure SetLineState(const AIndex: Integer; const AValue: TTextEditorLineState);
    procedure SetRanges(const AIndex: Integer; const ARange: TTextEditorLinesRange);
    procedure SetUnknownCharHigh;
  protected
    function CompareStrings(const S1, S2: string): Integer;
    function GetCapacity: Integer;
    function GetCount: Integer;
    function GetStrings(const AIndex: Integer): string;
    function GetText: string;
    procedure InsertItem(const AIndex: Integer; const AValue: string);
    procedure SetCapacity(AValue: Integer);
    procedure SetCommaText(const AValue: string);
    procedure SetEncoding(const AValue: System.SysUtils.TEncoding);
    procedure SetStrings(const AIndex: Integer; const AValue: string);
    procedure SetTabWidth(const AValue: Integer);
    procedure SetText(const AValue: string);
    procedure SetUpdateState(AUpdating: Boolean);
  public
    constructor Create(AOwner: TObject);
    destructor Destroy; override;
    function Add(const AValue: string): Integer;
    function DefaultLineBreak: string;
    function GetLengthOfLongestLine: Integer;
    function GetLineBreak(const AIndex: Integer): string;
    function GetTextLength: Integer;
    function InternationalCharacterFound(var AChar, ALine: Integer): Boolean;
    function ContainsFlag(const AFlag: TTextEditorStringFlag): Boolean;
    function LineBreakLength(const AIndex: Integer): Integer;
    function StringLength(const AIndex: Integer): Integer;
    function Updating: Boolean;
    procedure AddLine(const AValue: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure ClearCompareFlags;
    procedure CustomSort(const ABeginLine: Integer; const AEndLine: Integer; ACompare: TTextEditorStringListSortCompare); virtual;
    procedure Delete(const AIndex: Integer);
    procedure DeleteLines(const AIndex: Integer; const ACount: Integer);
    procedure DoTrimTrailingSpaces(const AIndex: Integer);
    procedure EndUpdate;
    procedure ExcludeFlag(const AIndex: Integer; const AFlag: TTextEditorStringFlag);
    procedure IncludeFlag(const AIndex: Integer; const AFlag: TTextEditorStringFlag);
    procedure Insert(AIndex: Integer; const AValue: string);
    procedure InsertLine(const AIndex: Integer; const AFlag: TTextEditorStringFlag);
    procedure InsertLines(const AIndex, ACount: Integer; const AModified: Boolean; const AStrings: TStrings = nil);
    procedure InsertText(const AIndex: Integer; const AText: string);
    procedure LoadFromFile(const AFileName: string; const AEncoding: System.SysUtils.TEncoding);
    procedure LoadFromStream(const AStream: TStream; const AEncoding: System.SysUtils.TEncoding = nil);
    procedure LoadPartFromStream(const AStream: TStream; const AFrom: TTextEditorPartialLoadFrom; const ARows: Integer; const AEncoding: System.SysUtils.TEncoding = nil);
    procedure LoadFromStrings(var AStrings: TStringList);
    procedure SaveToStream(AStream: TStream; const AEncoding: System.SysUtils.TEncoding = nil);
    procedure SetLineBreakFlags(const ALineBreak: TTextEditorLineBreak);
    procedure SetLineStates(const AIndexFrom: Integer; const AIndexTo: Integer; const ALineState: TTextEditorLineState);
    procedure Sort(const ABeginLine: Integer; const AEndLine: Integer); virtual;
    procedure SwapLines(const AIndex1, AIndex2: Integer);
    procedure Trim(const ATrimStyle: TTextEditorTrimStyle; const ABeginLine: Integer; const AEndLine: Integer);
    property BufferSize: Integer read FBufferSize write FBufferSize;
    property Columns: Boolean read FColumns write FColumns;
    property CommaText: string read GetCommaText write SetCommaText;
    property Count: Integer read FCount;
    property Encoding: TEncoding read FEncoding write SetEncoding;
    property ExpandedStringLengths[const AIndex: Integer]: Integer read GetExpandedStringLength;
    property ExpandedStrings[const AIndex: Integer]: string read GetExpandedString;
    property Flags[const AIndex: Integer]: TTextEditorStringFlags read GetFlags;
    property Items: PEditorStringRecordItems read FItems;
    property LineBreak: TTextEditorLineBreak read FLineBreak write FLineBreak default lbCRLF;
    property LineState[const AIndex: Integer]: TTextEditorLineState read GetLineState write SetLineState;
    property LoadingCancelled: Boolean read FLoadingCancelled write FLoadingCancelled;
    property OnAfterSetText: TNotifyEvent read FOnAfterSetText write FOnAfterSetText;
    property OnBeforePutted: TStringListChangeEvent read FOnBeforePutted write FOnBeforePutted;
    property OnBeforeSetText: TNotifyEvent read FOnBeforeSetText write FOnBeforeSetText;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnChanging: TNotifyEvent read FOnChanging write FOnChanging;
    property OnCleared: TNotifyEvent read FOnCleared write FOnCleared;
    property OnDeleted: TStringListChangeEvent read FOnDeleted write FOnDeleted;
    property OnInserted: TStringListChangeEvent read FOnInserted write FOnInserted;
    property OnPutted: TStringListChangeEvent read FOnPutted write FOnPutted;
    property Owner: TObject read FOwner write FOwner;
    property PaintProgress: TNotifyEvent read FPaintProgress write FPaintProgress;
    property ProgressPosition: Byte read FProgressPosition write FProgressPosition;
    property ProgressStep: Int64 read FProgressStep write FProgressStep;
    property ProgressType: TTextEditorProgressType read FProgressType write FProgressType;
    property Ranges[const AIndex: Integer]: TTextEditorLinesRange read GetRanges write SetRanges;
    property ShowProgress: Boolean read FShowProgress write FShowProgress;
    property SortOptions: TTextEditorSortOptions read FSortOptions write FSortOptions;
    property Streaming: Boolean read FStreaming write FStreaming;
    property Strings[const AIndex: Integer]: string read GetStrings write SetStrings; default;
    property TabWidth: Integer read FTabWidth write SetTabWidth;
    property Text: string read GetText write SetText;
    property TextLines[const AIndex: Integer]: string read GetTextLines;
    property TrailingLineBreak: Boolean read FTrailingLineBreak write FTrailingLineBreak;
    property TrimTrailingSpaces: Boolean read FTrimTrailingSpaces write FTrimTrailingSpaces;
    property UnknownCharHigh: Byte read FUnknownCharHigh;
    property UnknownCharsVisible: Boolean write FUnknownCharsVisible;
  end;

  ETextEditorLinesException = class(Exception);

implementation

uses
  System.Character, System.Math, FMX.TextEditor.Encoding, FMX.TextEditor.Language;

{ TTextEditorLines }

{$IFDEF TEXT_EDITOR_FMX_RANGE_CHECKS}
procedure ListIndexOutOfBounds(const AIndex: Integer);
begin
  raise ETextEditorLinesException.CreateFmt(STextEditorListIndexOutOfBounds, [AIndex]);
end;
{$ENDIF}

constructor TTextEditorLines.Create;
begin
  inherited Create;

  FCount := 0;
  FOwner := AOwner;
  FUpdateCount := 0;
  FIndexOfLongestLine := -1;
  FLengthOfLongestLine := 0;
  FLongestLineNeedsUpdate := False;
  FSavingToStream := False;
  FShowProgress := False;
  FTextLength := 0;
  TabWidth := 4;
  FTrailingLineBreak := False;
  FLineBreak := lbCRLF;
  FEncoding := TEncoding.Default;
  Add(EmptyStr);
end;

destructor TTextEditorLines.Destroy;
begin
  FOnChange := nil;
  FOnChanging := nil;

  if FCount > 0 then
    Finalize(FItems^[0], FCount);

  FCount := 0;
  SetCapacity(0);

  inherited;
end;

procedure TTextEditorLines.AddLine(const AValue: string);
begin
  Add(AValue + DefaultLineBreak);
end;

function TTextEditorLines.Add(const AValue: string): Integer;
begin
  Result := FCount;

  InsertItem(Result, AValue);

  if Assigned(OnInserted) then
    OnInserted(Self, Result, 1);
end;

function TTextEditorLines.CompareStrings(const S1, S2: string): Integer;
var
  LOptions: TCompareOptions;
begin
  if soRandom in FSortOptions then
    Exit(Random(2) - 1);

  LOptions := [];

  if soNatural in FSortOptions then
    Include(LOptions, coDigitAsNumbers);

  if soIgnoreCase in FSortOptions then
    Include(LOptions, coIgnoreCase);

  Result := string.Compare(S1, S2, LOptions);

  if soDesc in FSortOptions then
    Result := -1 * Result;
end;

function TTextEditorLines.GetLengthOfLongestLine: Integer;
var
  LMaxLength: Integer;
  LPStringRecord: PTextEditorStringRecord;
begin
  if FIndexOfLongestLine < 0 then
  begin
    LMaxLength := 0;

    if FCount > 0 then
    begin
      LPStringRecord := @FItems^[0];

      for var LIndex := 0 to FCount - 1 do
      begin
        if sfExpandedLengthUnknown in LPStringRecord^.Flags then
          ExpandString(LIndex);

        if LPStringRecord^.ExpandedLength > LMaxLength then
        begin
          LMaxLength := LPStringRecord^.ExpandedLength;
          FIndexOfLongestLine := LIndex;
        end;

        Inc(LPStringRecord);
      end;
    end;
  end;

  Result := if (FIndexOfLongestLine >= 0) and (FIndexOfLongestLine < FCount) then FItems^[FIndexOfLongestLine].ExpandedLength else 0;
end;

function TTextEditorLines.GetLineBreakFromFlags(const AFlags: TTextEditorStringFlags): string;
begin
  if (sfLineBreakCR in AFlags) and (sfLineBreakLF in AFlags) then
    Result := TControlCharacters.CarriageReturnLineFeed
  else
  if sfLineBreakLF in AFlags then
    Result := TControlCharacters.Linefeed
  else
  if sfLineBreakCR in AFlags then
    Result := TControlCharacters.CarriageReturn
  else
    Result := DefaultLineBreak;
end;

function TTextEditorLines.GetLineBreak(const AIndex: Integer): string;
var
  LFlags: TTextEditorStringFlags;
  LPStringRecord: PTextEditorStringRecord;
begin
  LFlags := [];
  LPStringRecord := @FItems^[AIndex];

  if Assigned(LPStringRecord) then
    LFlags := LPStringRecord^.Flags;

  Result := GetLineBreakFromFlags(LFlags);
end;

function TTextEditorLines.LineBreakLength(const AIndex: Integer): Integer;
var
  LLineBreak: string;
begin
  if (AIndex < 0) or (AIndex > FCount - 1) then
    Exit(0);

  if (AIndex = FCount - 1) and not FTrailingLineBreak then
    Result := 0
  else
  begin
    LLineBreak := GetLineBreak(AIndex);

    Result := LLineBreak.Length;
  end;
end;

function TTextEditorLines.StringLength(const AIndex: Integer): Integer;
begin
  Result := if (AIndex < 0) or (AIndex > FCount - 1) then 0 else FItems^[AIndex].TextLine.Length;
end;

function TTextEditorLines.Updating: Boolean;
begin
  Result := FUpdateCount > 0;
end;

procedure TTextEditorLines.BeginUpdate;
begin
  if FUpdateCount = 0 then
    SetUpdateState(True);

  Inc(FUpdateCount);
end;

procedure TTextEditorLines.Clear;
begin
  if FCount <> 0 then
  begin
    Finalize(FItems^[0], FCount);
    FCount := 0;
    SetCapacity(0);

    if Assigned(FOnCleared) then
      FOnCleared(Self);
  end;

  FIndexOfLongestLine := -1;
  FLengthOfLongestLine := 0;
  InvalidateTextCache;
end;

procedure TTextEditorLines.Delete(const AIndex: Integer);
begin
{$IFDEF TEXT_EDITOR_FMX_RANGE_CHECKS}
  if (AIndex < 0) or (AIndex > FCount) then
    ListIndexOutOfBounds(AIndex);
{$ENDIF}

  if not IsValidIndex(AIndex) then
    Exit;

  Finalize(FItems^[AIndex]);
  Dec(FCount);

  if AIndex < FCount then
    System.Move(FItems[AIndex + 1], FItems[AIndex], (FCount - AIndex) * TEXT_EDITOR_STRING_RECORD_SIZE);

  FIndexOfLongestLine := -1;
  InvalidateTextCache;

  if Assigned(FOnDeleted) then
    FOnDeleted(Self, AIndex, 1);
end;

procedure TTextEditorLines.DeleteLines(const AIndex: Integer; const ACount: Integer);
var
  LCount: Integer;
  LLinesAfter: Integer;
begin
  LCount := ACount;

  if LCount > 0 then
  begin
{$IFDEF TEXT_EDITOR_FMX_RANGE_CHECKS}
    if (AIndex < 0) or (AIndex > FCount) then
      ListIndexOutOfBounds(AIndex);
{$ENDIF}

    if not IsValidIndex(AIndex) then
      Exit;

    LLinesAfter := FCount - (AIndex + LCount);

    if LLinesAfter < 0 then
      LCount := FCount - AIndex - 1;

    Finalize(FItems^[AIndex], LCount);

    if LLinesAfter > 0 then
      System.Move(FItems[AIndex + LCount], FItems[AIndex], LLinesAfter * TEXT_EDITOR_STRING_RECORD_SIZE);

    Dec(FCount, LCount);

    FIndexOfLongestLine := -1;
    InvalidateTextCache;

    if Assigned(FOnDeleted) then
      FOnDeleted(Self, AIndex, LCount);
  end;
end;

function TTextEditorLines.ExpandString(const AIndex: Integer): string;
var
  LHasTabs: Boolean;
begin
  with FItems^[AIndex] do
  begin
    if TextLine.IsEmpty then
    begin
      Result := '';

      Exclude(Flags, sfExpandedLengthUnknown);
      Exclude(Flags, sfHasTabs);
      Include(Flags, sfHasNoTabs);

      ExpandedLength := 0;
    end
    else
    begin
      Result := ConvertTabs(TextLine, FTabWidth, LHasTabs, FColumns);

      Exclude(Flags, sfExpandedLengthUnknown);
      Exclude(Flags, sfHasTabs);
      Exclude(Flags, sfHasNoTabs);
      Include(Flags, if LHasTabs then sfHasTabs else sfHasNoTabs);

      ExpandedLength := Result.Length;
    end;
  end;
end;

function NextChar(APChar: PChar): PChar;
begin
  Result := APChar;

  if (Result <> nil) and (Result^ <> #0) then
  begin
    Inc(Result);

    if Result^.IsLowSurrogate then
      Inc(Result);

    while Result^.GetUnicodeCategory = TUnicodeCategory.ucNonSpacingMark do
      Inc(Result);
  end;
end;

function TTextEditorLines.GetCommaText: string;
var
  LCount: Integer;
  LDelimiter: Char;
  LQuoteChar: Char;
  LDelimiters: set of Char;
  LUniDelimiters: Boolean;
  LStringBuilder: TStringBuilder;
  LText: string;
  LPChar: PChar;
begin
  LCount := GetCount;
  LDelimiter := ',';
  LQuoteChar := '"';

  if (LCount = 1) and (GetTextLines(0) = '') then
    Result := if LQuoteChar = #0 then '' else LQuoteChar + LQuoteChar
  else
  begin
    Result := '';

    LDelimiters := [];
    LUniDelimiters := False;

    if LQuoteChar <> #0 then
    begin
      LDelimiters := [Char(#0)];
      LUniDelimiters := (LQuoteChar >= #256) or (LDelimiter >= #256);

      if not LUniDelimiters then
        LDelimiters := LDelimiters + [Char(LQuoteChar), Char(LDelimiter)];

      LDelimiters := LDelimiters + [Char(#1)..Char(' ')];
    end;

    LStringBuilder := TStringBuilder.Create;
    try
      for var LIndex := 0 to LCount - 1 do
      begin
        LText := GetTextLines(LIndex);

        if LQuoteChar <> #0 then
        begin
          LPChar := PChar(LText);

          while not ((LPChar^ in LDelimiters) or LUniDelimiters and ((LPChar^ = LQuoteChar) or (LPChar^ = LDelimiter))) do
            LPChar := NextChar(LPChar);

          if (LPChar^ <> #0) then
            LText := AnsiQuotedStr(LText, LQuoteChar);
        end;

        LStringBuilder.Append(LText);
        LStringBuilder.Append(LDelimiter);
      end;

      if LStringBuilder.Length > 0 then
      begin
        LStringBuilder.Length := LStringBuilder.Length - 1;

        Result := LStringBuilder.ToString(True);
      end;
    finally
      LStringBuilder.Free;
    end;
  end;
end;

function TTextEditorLines.IsValidIndex(const AIndex: Integer): Boolean;
begin
  Result := (AIndex >= 0) and (AIndex < FCount);
end;

function TTextEditorLines.GetStrings(const AIndex: Integer): string;
begin
  Result := if IsValidIndex(AIndex) then FItems^[AIndex].TextLine else '';
end;

function TTextEditorLines.GetFlags(const AIndex: Integer): TTextEditorStringFlags;
begin
  Result := if IsValidIndex(AIndex) then FItems^[AIndex].Flags else [];
end;

function TTextEditorLines.GetTextLines(const AIndex: Integer): string;
begin
  Result := if IsValidIndex(AIndex) then FItems^[AIndex].TextLine else '';
end;

function TTextEditorLines.GetCapacity: Integer;
begin
  Result := FCapacity;
end;

function TTextEditorLines.GetCount: Integer;
begin
  Result := FCount;
end;

function TTextEditorLines.GetExpandedString(const AIndex: Integer): string;
begin
  if IsValidIndex(AIndex) then
    Result := if sfHasNoTabs in FItems^[AIndex].Flags then GetStrings(AIndex) else ExpandString(AIndex)
  else
    Result := '';
end;

function TTextEditorLines.GetExpandedStringLength(const AIndex: Integer): Integer;
begin
  if IsValidIndex(AIndex) then
    Result := if sfExpandedLengthUnknown in FItems^[AIndex].Flags then ExpandedStrings[AIndex].Length else FItems^[AIndex].ExpandedLength
  else
    Result := 0;
end;

function TTextEditorLines.GetLineState(const AIndex: Integer): TTextEditorLineState;
var
  LFlags: TTextEditorStringFlags;
begin
  Result := lsNone;

  if IsValidIndex(AIndex) then
  begin
    LFlags := FItems^[AIndex].Flags;

    if sfLineStateNormal in LFlags then
      Result := lsNormal
    else
    if sfLineStateModified in LFlags then
      Result := lsModified;
  end;
end;

procedure TTextEditorLines.ExcludeFlag(const AIndex: Integer; const AFlag: TTextEditorStringFlag);
begin
  if IsValidIndex(AIndex) then
    Exclude(FItems^[AIndex].Flags, AFlag);
end;

procedure TTextEditorLines.IncludeFlag(const AIndex: Integer; const AFlag: TTextEditorStringFlag);
begin
  if IsValidIndex(AIndex) then
    Include(FItems^[AIndex].Flags, AFlag);
end;

procedure TTextEditorLines.SetLineState(const AIndex: Integer; const AValue: TTextEditorLineState);
begin
  if IsValidIndex(AIndex) then
  with FItems^[AIndex] do
  if AValue = lsNormal then
  begin
    Exclude(Flags, sfLineStateModified);
    Include(Flags, sfLineStateNormal);
  end
  else
  if AValue = lsModified then
  begin
    Exclude(Flags, sfLineStateNormal);
    Include(Flags, sfLineStateModified);
  end;
end;

function TTextEditorLines.GetRanges(const AIndex: Integer): TTextEditorLinesRange;
begin
  Result := if IsValidIndex(AIndex) then FItems^[AIndex].Range else nil;
end;

function TTextEditorLines.GetTextLength: Integer;
begin
  Result := 0;

  for var LIndex := 0 to FCount - 1 do
  with FItems^[LIndex] do
  begin
    if FSavingToStream and TrimTrailingSpaces then
      TextLine := FMX.TextEditor.Utils.TrimRight(TextLine);

    if FSavingToStream and (sfEmptyLine in Flags) then
      Continue;

    Inc(Result, TextLine.Length + LineBreakLength(LIndex));
  end;
end;

function TTextEditorLines.InternationalCharacterFound(var AChar, ALine: Integer): Boolean;
var
  LLength: Integer;
  LPValue, LPLastChar, LPStart: PChar;
  LStringRecord: TTextEditorStringRecord;
begin
  Result := True;

  for var LIndex := 0 to FCount - 1 do
  begin
    LStringRecord := FItems^[LIndex];

    LLength := LStringRecord.TextLine.Length;

    if LLength > 0 then
    begin
      LPValue := @LStringRecord.TextLine[1];
      LPStart := LPValue;
      LPLastChar := @LStringRecord.TextLine[LLength];

      while LPValue <= LPLastChar do
      begin
        if Ord(LPValue^) > TCharacters.AnsiCharHigh then
        begin
          ALine := LIndex;
          AChar := LPValue - LPStart + 1;

          Exit;
        end;

        Inc(LPValue);
      end;
    end;
  end;

  Result := False;
end;

function TTextEditorLines.GetPartialTextLength(const AStart, AEnd: Integer): Integer;
begin
  Result := 0;

  for var LIndex := AStart to AEnd - 1 do
  with FItems^[LIndex] do
  begin
    if FSavingToStream and TrimTrailingSpaces then
      TextLine := FMX.TextEditor.Utils.TrimRight(TextLine);

    if FSavingToStream and (sfEmptyLine in Flags) then
      Continue;

    Inc(Result, TextLine.Length + LineBreakLength(LIndex));
  end;
end;

function TTextEditorLines.ContainsFlag(const AFlag: TTextEditorStringFlag): Boolean;
begin
  Result := False;

  for var LIndex := 0 to FCount - 1 do
  if AFlag in FItems^[LIndex].Flags then
    Exit(True);
end;

procedure TTextEditorLines.ClearCompareFlags;
begin
  for var LIndex := 0 to FCount - 1 do
    Exclude(FItems^[LIndex].Flags, sfModify);

  for var LIndex := Count - 1 downto 0 do
  if sfEmptyLine in FItems^[LIndex].Flags then
  begin
    Finalize(FItems^[LIndex]);
    Dec(FCount);

    if LIndex < FCount then
      System.Move(FItems[LIndex + 1], FItems[LIndex], (FCount - LIndex) * TEXT_EDITOR_STRING_RECORD_SIZE);
  end;
end;

function TTextEditorLines.DefaultLineBreak: string;
begin
  case FLineBreak of
    lbCRLF:
      Result := TControlCharacters.CarriageReturnLinefeed;
    lbCR:
      Result := TControlCharacters.CarriageReturn;
    lbLF:
      Result := TControlCharacters.Linefeed;
  end;
end;

function TTextEditorLines.GetPartialTextStr(const AStart, AEnd: Integer): string;
var
  LSize: Integer;
  LPValue: PChar;
  LIndex2, LLength, LLineBreakLength: Integer;
  LLineBreak: string;
  LStringRecord: TTextEditorStringRecord;
begin
  LSize := if FTextLength = 0 then GetPartialTextLength(AStart, AEnd) else FTextLength;

  SetString(Result, nil, LSize);

  FTextLength := 0;

  LPValue := Pointer(Result);

  for var LIndex := AStart to AEnd - 1 do
  begin
    LStringRecord := FItems^[LIndex];

    if FSavingToStream and (sfEmptyLine in LStringRecord.Flags) then
      Continue;

    LLineBreak := GetLineBreakFromFlags(LStringRecord.Flags);
    LLineBreakLength := LLineBreak.Length;
    LLength := LStringRecord.TextLine.Length;

    if LLength <> 0 then
    begin
      System.Move(Pointer(LStringRecord.TextLine)^, LPValue^, LLength * SizeOf(Char));

      LIndex2 := 0;

      while LIndex2 < LLength do
      begin
        if LPValue^ = TControlCharacters.Substitute then
          LPValue^ := TControlCharacters.Null;

        Inc(LPValue);
        Inc(LIndex2);
      end;
    end;

    if FTrailingLineBreak or (LIndex < Count - 1) then
    begin
      System.Move(Pointer(LLineBreak)^, LPValue^, LLineBreakLength * SizeOf(Char));
      Inc(LPValue, LLineBreakLength);
    end;
  end;
end;

function TTextEditorLines.GetText: string;
var
  LSize: Integer;
  LStringRecord: TTextEditorStringRecord;
  LPValue: PChar;
  LIndex2, LLength, LLineBreakLength: Integer;
  LLineBreak: string;
begin
  LSize := if FTextLength = 0 then GetTextLength else FTextLength;

  FTextLength := 0;

  SetString(Result, nil, LSize);

  LPValue := Pointer(Result);

  for var LIndex := 0 to FCount - 1 do
  begin
    LStringRecord := FItems^[LIndex];

    if FSavingToStream and (sfEmptyLine in LStringRecord.Flags) then
      Continue;

    LLineBreak := GetLineBreakFromFlags(LStringRecord.Flags);
    LLineBreakLength := LLineBreak.Length;
    LLength := LStringRecord.TextLine.Length;

    if LLength <> 0 then
    begin
      System.Move(Pointer(LStringRecord.TextLine)^, LPValue^, LLength * SizeOf(Char));
      LIndex2 := 0;

      while LIndex2 < LLength do
      begin
        if LPValue^ = TControlCharacters.Substitute then
          LPValue^ := TControlCharacters.Null;

        Inc(LPValue);
        Inc(LIndex2);
      end;
    end;

    if FTrailingLineBreak or (LIndex < Count - 1) then
    begin
      System.Move(Pointer(LLineBreak)^, LPValue^, LLineBreakLength * SizeOf(Char));
      Inc(LPValue, LLineBreakLength);
    end;
  end;
end;

procedure TTextEditorLines.Grow;
begin
  SetCapacity(GrowCollection(FCapacity, FCount + 1));
end;

procedure TTextEditorLines.InvalidateTextCache;
begin
  FTextLength := 0;
end;

procedure TTextEditorLines.Insert(AIndex: Integer; const AValue: string);
begin
{$IFDEF TEXT_EDITOR_FMX_RANGE_CHECKS}
  if (AIndex < 0) or (AIndex > FCount) then
    ListIndexOutOfBounds(AIndex);
{$ENDIF}
  BeginUpdate;

  InsertItem(AIndex, AValue);

  EndUpdate;

  if Assigned(FOnInserted) then
    FOnInserted(Self, AIndex, 1);
end;

procedure TTextEditorLines.InsertItem(const AIndex: Integer; const AValue: string);
begin
  if FCount = FCapacity then
    Grow;

  if AIndex < FCount then
    System.Move(FItems^[AIndex], FItems^[AIndex + 1], (FCount - AIndex) * TEXT_EDITOR_STRING_RECORD_SIZE);

  FIndexOfLongestLine := -1;
  InvalidateTextCache;

  with FItems^[AIndex] do
  begin
    Pointer(TextLine) := nil;
    TextLine := AValue;
    Range := nil;
    RangeDepth := 0;
    ExpandedLength := -1;
    Flags := [sfExpandedLengthUnknown];
  end;

  Inc(FCount);
end;

procedure TTextEditorLines.InsertLine(const AIndex: Integer; const AFlag: TTextEditorStringFlag);
begin
{$IFDEF TEXT_EDITOR_FMX_RANGE_CHECKS}
  if (AIndex < 0) or (AIndex > FCount) then
    ListIndexOutOfBounds(AIndex);
{$ENDIF}
  if FCount = FCapacity then
    Grow;

  if AIndex < FCount then
    System.Move(FItems^[AIndex], FItems^[AIndex + 1], (FCount - AIndex) * TEXT_EDITOR_STRING_RECORD_SIZE);

  FIndexOfLongestLine := -1;
  InvalidateTextCache;

  with FItems^[AIndex] do
  begin
    Pointer(TextLine) := nil;
    TextLine := '';
    Range := nil;
    RangeDepth := 0;
    ExpandedLength := -1;
    Flags := [AFlag];
  end;

  Inc(FCount);

  if Assigned(OnInserted) and (AFlag <> sfEmptyLine) then
    OnInserted(Self, AIndex, 1);
end;

procedure TTextEditorLines.InsertLines(const AIndex, ACount: Integer; const AModified: Boolean; const AStrings: TStrings = nil);
var
  LIndex: Integer;
begin
{$IFDEF TEXT_EDITOR_FMX_RANGE_CHECKS}
  if (AIndex < 0) or (AIndex > FCount) then
    ListIndexOutOfBounds(AIndex);
{$ENDIF}
  if ACount > 0 then
  begin
    SetCapacity(FCount + ACount);

    if AIndex < FCount then
      System.Move(FItems^[AIndex], FItems^[AIndex + ACount], (FCount - AIndex) * TEXT_EDITOR_STRING_RECORD_SIZE);

    FIndexOfLongestLine := -1;
    InvalidateTextCache;

    LIndex := 0;

    for var LLine := AIndex to AIndex + ACount - 1 do
    with FItems^[LLine] do
    begin
      Pointer(TextLine) := nil;

      if Assigned(AStrings) then
        TextLine := AStrings[LIndex];

      Inc(LIndex);
      Range := nil;
      RangeDepth := 0;
      ExpandedLength := -1;
      Flags := if AModified then [sfExpandedLengthUnknown, sfLineStateModified] else [sfExpandedLengthUnknown];
    end;

    Inc(FCount, ACount);

    if Assigned(OnInserted) then
      OnInserted(Self, AIndex, ACount);
  end;
end;

procedure TTextEditorLines.InsertText(const AIndex: Integer; const AText: string);
var
  LStringList: TStringList;
begin
  if AText.IsEmpty then
    Exit;

  LStringList := TStringList.Create;
  try
    LStringList.Text := AText;
    InsertLines(AIndex, LStringList.Count, True, LStringList);
  finally
    LStringList.Free;
  end;
end;

procedure TTextEditorLines.SetUnknownCharHigh;
begin
  FUnknownCharHigh := 0;

  if FUnknownCharsVisible then
  begin
    if Encoding = System.SysUtils.TEncoding.ANSI then
      FUnknownCharHigh := TCharacters.ANSICharHigh
    else
    if Encoding = System.SysUtils.TEncoding.ASCII then
      FUnknownCharHigh := TCharacters.ASCIICharHigh;
  end;
end;

function StringListCompareStrings(const AList: TTextEditorLines; const ALeft, ARight: Integer): Integer;
begin
  Result := AList.CompareStrings(AList[ALeft], AList[ARight]);
end;

procedure TTextEditorLines.SetLineBreakFlags(const ALineBreak: TTextEditorLineBreak);
begin
  for var LLine := 0 to Count - 1 do
  with Items^[LLine] do
  case ALineBreak of
    lbCRLF:
      begin
        Include(Flags, sfLineBreakCR);
        Include(Flags, sfLineBreakLF);
      end;
    lbCR:
      begin
        Include(Flags, sfLineBreakCR);
        Exclude(Flags, sfLineBreakLF);
      end;
    lbLF:
      begin
        Exclude(Flags, sfLineBreakCR);
        Include(Flags, sfLineBreakLF);
      end;
  end;
end;

procedure TTextEditorLines.SetLineStates(const AIndexFrom: Integer; const AIndexTo: Integer; const ALineState: TTextEditorLineState);
begin
  for var LIndex := AIndexFrom to AIndexTo do
  with FItems^[LIndex] do
  case ALineState of
    lsNormal:
      if sfLineStateModified in Flags then
      begin
        Exclude(Flags, sfLineStateModified);
        Include(Flags, sfLineStateNormal);
      end;
    lsModified:
      begin
        Exclude(Flags, sfLineStateNormal);
        Include(Flags, sfLineStateModified);
      end;
  end;
end;

procedure TTextEditorLines.Sort(const ABeginLine: Integer; const AEndLine: Integer);
begin
  CustomSort(ABeginLine, AEndLine, StringListCompareStrings);
end;

procedure TTextEditorLines.Trim(const ATrimStyle: TTextEditorTrimStyle; const ABeginLine: Integer; const AEndLine: Integer);
begin
  for var LIndex := ABeginLine to AEndLine do
  with FItems^[LIndex] do
  case ATrimStyle of
    tsBoth:
      TextLine := FMX.TextEditor.Utils.Trim(TextLine);
    tsLeft:
      TextLine := FMX.TextEditor.Utils.TrimLeft(TextLine);
    tsRight:
      TextLine := FMX.TextEditor.Utils.TrimRight(TextLine);
  end;
end;

procedure TTextEditorLines.CustomSort(const ABeginLine: Integer; const AEndLine: Integer;
  ACompare: TTextEditorStringListSortCompare);
begin
  if FCount > 1 then
    QuickSort(ABeginLine, AEndLine, ACompare);
end;

procedure TTextEditorLines.SwapLines(const AIndex1, AIndex2: Integer);
var
  LItem1: PTextEditorStringRecord;
  LItem2: PTextEditorStringRecord;
  LTemp: TTextEditorStringRecord;
begin
  LItem1 := @FItems[AIndex1];
  LItem2 := @FItems[AIndex2];
  LTemp := LItem1^;

  LItem1^ := LItem2^;
  LItem2^ := LTemp;
end;

procedure TTextEditorLines.QuickSort(const ALeft, ARight: Integer; const ACompare: TTextEditorStringListSortCompare);
var
  LLeft, LRight, LMiddle: Integer;
begin
  LLeft := ALeft;
  LRight := ARight;
  LMiddle := (ALeft + ARight) shr 1;

  repeat
    while ACompare(Self, LLeft, LMiddle) < 0 do
      Inc(LLeft);

    while ACompare(Self, LRight, LMiddle) > 0 do
      Dec(LRight);

    if LLeft <= LRight then
    begin
      if LLeft <> LRight then
        SwapLines(LLeft, LRight);

      if LMiddle = LLeft then
        LMiddle := LRight
      else
      if LMiddle = LRight then
        LMiddle := LLeft;

      Inc(LLeft);
      Dec(LRight);
    end;
  until LLeft > LRight;

  if LRight > ALeft then
    QuickSort(ALeft, LRight, ACompare);

  if LLeft < ARight then
    QuickSort(LLeft, ARight, ACompare);
end;

procedure TTextEditorLines.LoadFromStrings(var AStrings: TStringList);
begin
  FStreaming := True;

  BeginUpdate;
  try
    if Assigned(FOnBeforeSetText) then
      FOnBeforeSetText(Self);

    Clear;
    FIndexOfLongestLine := -1;
    InvalidateTextCache;
    FCount := AStrings.Count;

    if FCount > 0 then
    begin
      SetCapacity(AStrings.Capacity);

      for var LIndex := 0 to FCount - 1 do
      with FItems^[LIndex] do
      begin
        Pointer(TextLine) := nil;
        TextLine := AStrings[LIndex];
        Range := nil;
        RangeDepth := 0;
        ExpandedLength := -1;
        Flags := [sfExpandedLengthUnknown];
        OriginalLineNumber := LIndex;
      end;
    end;
  finally
    EndUpdate;
  end;

  if Assigned(FOnInserted) then
    FOnInserted(Self, 0, FCount);

  if Assigned(FOnChange) then
    FOnChange(Self);

  if Assigned(FOnAfterSetText) then
    FOnAfterSetText(Self);

  FStreaming := False;
end;

procedure TTextEditorLines.LoadFromFile(const AFileName: string; const AEncoding: System.SysUtils.TEncoding);
var
  LFileStream: TFileStream;
begin
  if not FileExists(AFilename) then
    Exit;

  LFileStream := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyWrite);
  try
    LoadFromStream(LFileStream, AEncoding);
  finally
    LFileStream.Free;
  end;
end;

function TTextEditorLines.GetEncoding(const AStream: TStream; const AEncoding: System.SysUtils.TEncoding): System.SysUtils.TEncoding;
var
  LBufferSize: Int64;
  LBuffer: TBytes;
  LWithBOM: Boolean;
begin
  Result := nil;

  if Assigned(AEncoding) then
    Result := AEncoding
  else
  begin
    LBufferSize := if AStream.Size > FBufferSize then FBufferSize else AStream.Size;

    SetLength(LBuffer, LBufferSize);

    AStream.ReadBuffer(LBuffer, Length(LBuffer));
    try
      if IsUTF8Buffer(LBuffer, LWithBOM) then
        Result := if LWithBOM then TEncoding.UTF8 else FMX.TextEditor.Encoding.TEncoding.UTF8WithoutBOM
      else
        System.SysUtils.TEncoding.GetBufferEncoding(LBuffer, Result);
    finally
      SetLength(LBuffer, 0);
    end;
  end;
end;

procedure TTextEditorLines.LoadFromStream(const AStream: TStream; const AEncoding: System.SysUtils.TEncoding = nil);
var
  LBufferSize: Int64;
  LProgress: Int64;
  LProgressPosition: Int64;
  LLineBreak: Boolean;
  LStreamReader: TStreamReader;
  LPValue, LPLastChar, LPStartValue: PChar;
  LContent: string;
  LReadCount: Integer;
  LTempLine: string;
  LCharBuffer: TCharArray;
  LFlags: TTextEditorStringFlags;
begin
  FStreaming := True;
  FLoadingCancelled := False;

  Encoding := GetEncoding(AStream, AEncoding);

  LProgress := FProgressStep;
  LProgressPosition := 0;
  LLineBreak := True;

  BeginUpdate;
  try
    Clear;

    AStream.Position := 0;
    LBufferSize := if AStream.Size > FBufferSize then FBufferSize else AStream.Size;

    LStreamReader := TStreamReader.Create(AStream, Encoding, True, LBufferSize);
    try
      try
        SetLength(LCharBuffer, LBufferSize);

        while not LStreamReader.EndOfStream and not FLoadingCancelled do
        begin
          LReadCount := LStreamReader.ReadBlock(LCharBuffer, 0, LBufferSize);

          if LReadCount > 0 then
          begin
            SetString(LContent, PChar(@LCharBuffer[0]), LReadCount);

            LPValue := @LContent[1];
            LPLastChar := @LContent[LReadCount];

            while LPValue <= LPLastChar do
            begin
              LPStartValue := LPValue;

              while LPValue <= LPLastChar do
              begin
                if IsLineTerminatorCharacter(LPValue^) then
                  Break;

                if LPValue^ = TControlCharacters.Null then
                  LPValue^ := TControlCharacters.Substitute;

                Inc(LPValue);
              end;

              if FCount = FCapacity then
                Grow;

              with FItems^[FCount] do
              begin
                if LLineBreak then
                  Pointer(TextLine) := nil;

                if LPValue = LPStartValue then
                  TextLine := ''
                else
                  SetString(TextLine, LPStartValue, LPValue - LPStartValue);

                if not LLineBreak then
                  TextLine := LTempLine + TextLine;

                Range := nil;

                RangeDepth := 0;
                ExpandedLength := -1;
                Flags := [sfExpandedLengthUnknown];
                OriginalLineNumber := FCount;

                if LPValue^ = TControlCharacters.CarriageReturn then
                begin
                  Inc(LPValue);
                  Include(Flags, sfLineBreakCR);
                end;

                if LPValue^ = TControlCharacters.Linefeed then
                begin
                  Inc(LPValue);
                  Include(Flags, sfLineBreakLF);
                end;

                LLineBreak := Flags * [sfLineBreakCR, sfLineBreakLF] <> [];

                if LLineBreak then
                  Inc(FCount)
                else
                  LTempLine := TextLine;
              end;

              if FShowProgress then
              begin
                Inc(LProgressPosition, LPValue - LPStartValue);

                if LProgressPosition > LProgress then
                begin
                  Inc(FProgressPosition);

                  if Assigned(FPaintProgress) then
                    FPaintProgress(nil);

                  Inc(LProgress, FProgressStep);
                end;
              end;
            end;
          end;
        end;

        if not LLineBreak then
          Inc(FCount);

        if FCount > 0 then
        begin
          if LLineBreak then
          begin
            if FCount = FCapacity then
              Grow;

            with FItems^[FCount] do
            begin
              Pointer(TextLine) := nil;
              TextLine := '';
              Range := nil;
              RangeDepth := 0;
              ExpandedLength := -1;
              Flags := [sfExpandedLengthUnknown];
              OriginalLineNumber := FCount;
            end;

            Inc(FCount);
          end;

          LFlags := FItems^[0].Flags;

          if (sfLineBreakCR in LFlags) and (sfLineBreakLF in LFlags) then
            LineBreak := lbCRLF
          else
          if sfLineBreakCR in LFlags then
            LineBreak := lbCR
          else
          if sfLineBreakLF in LFlags then
            LineBreak := lbLF;
        end;
      except
        on E: Exception do
          raise ETextEditorLinesException.Create(E.Message);
      end;
    finally
      LStreamReader.Free;
    end;
  finally
    EndUpdate;
  end;

  FStreaming := False;
end;

procedure TTextEditorLines.LoadFirstRows(const AStream: TStream; const AStringList: TStringList; const ARows: Integer; const AEncoding: System.SysUtils.TEncoding);
var
  LSavedPosition: Int64;
  LReader: TStreamReader;
  LCount: Integer;
  LLine: string;
begin
  AStringList.Clear;

  if AStream.Size = 0 then
    Exit;

  LSavedPosition := AStream.Position;
  try
    AStream.Position := 0;

    LReader := TStreamReader.Create(AStream, AEncoding);
    try
      LCount := 0;

      while not LReader.EndOfStream and (LCount < ARows) do
      begin
        LLine := LReader.ReadLine;

        AStringList.Add(LLine);

        Inc(LCount);
      end;
    finally
      LReader.Free;
    end;
  finally
    AStream.Position := LSavedPosition;
  end;
end;

procedure TTextEditorLines.LoadLastRows(const AStream: TStream; const AStringList: TStringList; const ARows: Integer; const AEncoding: System.SysUtils.TEncoding);
const
  CHUNK_SIZE = 4096;
var
  LSavedPosition: Int64;
  LBuffer: TBytes;
  LFilePos: Int64;
  LBytesRead: Integer;
  LinesFound: Integer;
  LStartPos: Int64;
  LChunkSize: Integer;
  LReader: TStreamReader;
begin
  AStringList.Clear;

  if AStream.Size = 0 then
    Exit;

  LSavedPosition := AStream.Position;
  try
    LFilePos := AStream.Size;
    LinesFound := 0;
    LStartPos := 0;
    SetLength(LBuffer, CHUNK_SIZE);

    if LFilePos > 0 then
      Dec(LFilePos);

    while (LFilePos > 0) and (LinesFound < ARows) do
    begin
      LChunkSize := Min(CHUNK_SIZE, LFilePos);
      LFilePos := LFilePos - LChunkSize;
      AStream.Position := LFilePos;
      LBytesRead := AStream.Read(LBuffer[0], LChunkSize);

      for var LIndex := LBytesRead - 1 downto 0 do
      if LBuffer[LIndex] = 10 then
      begin
        Inc(LinesFound);

        if LinesFound = ARows then
        begin
          LStartPos := LFilePos + LIndex + 1;
          Break;
        end;
      end;
    end;

    AStream.Position := LStartPos;

    LReader := TStreamReader.Create(AStream, AEncoding, False);
    try
      while not LReader.EndOfStream do
        AStringList.Add(LReader.ReadLine);
    finally
      LReader.Free;
    end;
  finally
    AStream.Position := LSavedPosition;
  end;
end;

procedure TTextEditorLines.LoadPartFromStream(const AStream: TStream; const AFrom: TTextEditorPartialLoadFrom; const ARows: Integer; const AEncoding: System.SysUtils.TEncoding = nil);
var
  LStringList: TStringList;
  LStringStream: TStringStream;
begin
  Encoding := GetEncoding(AStream, AEncoding);

  LStringList := TStringList.Create;
  try
    case AFrom of
      plfHead: LoadFirstRows(AStream, LStringList, ARows, Encoding);
      plfTail: LoadLastRows(AStream, LStringList, ARows, Encoding);
    end;

    LStringStream := TStringStream.Create;
    try
      LStringList.SaveToStream(LStringStream);

      LoadFromStream(LStringStream, Encoding);
    finally
      LStringStream.Free;
    end;
  finally
    LStringList.Free;
  end;
end;

procedure TTextEditorLines.SaveToStream(AStream: TStream; const AEncoding: System.SysUtils.TEncoding);
var
  LBuffer: TBytes;
  LPreamble: TArray<Byte>;
  LText: string;
  LStart, LPreviousStart, LEnd, LLineInc: Integer;
begin
  if Assigned(AEncoding) then
    FEncoding := AEncoding;

  FStreaming := True;
  FSavingToStream := True;
  try
    LPreamble := FEncoding.GetPreamble;

    if Length(LPreamble) > 0 then
      AStream.WriteBuffer(LPreamble[0], Length(LPreamble));

    FTextLength := GetTextLength;

    if FTextLength >= TMaxValues.TextLength then
    begin
      LPreviousStart := 0;
      LEnd := 0;
      LLineInc := FCount shr 1;

      while LEnd < FCount do
      begin
        LStart := LEnd;
        LEnd := Min(LEnd + LLineInc, FCount);
        FTextLength := GetPartialTextLength(LStart, LEnd);

        if FTextLength >= TMaxValues.TextLength then
        begin
          LEnd := LPreviousStart;
          LLineInc := LLineInc shr 1;
        end
        else
        begin
          LPreviousStart := LStart;
          LText := GetPartialTextStr(LStart, LEnd);
          LBuffer := FEncoding.GetBytes(LText);
          SetLength(LText, 0);
          AStream.WriteBuffer(LBuffer[0], Length(LBuffer));
        end;
      end
    end
    else
    if FTextLength > 0 then
    begin
      LText := GetText;
      LBuffer := FEncoding.GetBytes(LText);
      SetLength(LText, 0);
      AStream.WriteBuffer(LBuffer[0], Length(LBuffer));
    end;
  finally
    InvalidateTextCache;
    FSavingToStream := False;
    FStreaming := False;
  end;
end;

procedure TTextEditorLines.SetStrings(const AIndex: Integer; const AValue: string);
var
  LHasTabs: Boolean;
begin
  if (AIndex = 0) and (FCount = 0) or (FCount = AIndex) then
  begin
    Add(AValue);
    Include(FItems^[AIndex].Flags, sfLineStateModified);
  end
  else
  begin
{$IFDEF TEXT_EDITOR_FMX_RANGE_CHECKS}
    if (AIndex < 0) or (AIndex >= FCount) then
      ListIndexOutOfBounds(AIndex);
{$ENDIF}
    if not IsValidIndex(AIndex) then
      Exit;

    if Assigned(OnBeforePutted) then
      OnBeforePutted(Self, AIndex, 1);

    with FItems^[AIndex] do
    begin
      Include(Flags, sfExpandedLengthUnknown);
      Exclude(Flags, sfHasTabs);
      Exclude(Flags, sfHasNoTabs);
      Exclude(Flags, sfEmptyLine);
      TextLine := AValue;
      InvalidateTextCache;
      Include(Flags, sfLineStateModified);
    end;

    if FIndexOfLongestLine <> -1 then
    begin
      if FItems^[FIndexOfLongestLine].ExpandedLength < ConvertTabs(AValue, FTabWidth, LHasTabs, FColumns).Length then
        FIndexOfLongestLine := AIndex;
    end;

    if Assigned(FOnPutted) then
      FOnPutted(Self, AIndex, 1);
  end;
end;

procedure TTextEditorLines.DoTrimTrailingSpaces(const AIndex: Integer);
begin
{$IFDEF TEXT_EDITOR_FMX_RANGE_CHECKS}
  if IsValidIndex(AIndex) then
{$ENDIF}
  with FItems^[AIndex] do
  begin
    TextLine := FMX.TextEditor.Utils.TrimRight(TextLine);
    InvalidateTextCache;
  end;
end;

procedure TTextEditorLines.EndUpdate;
begin
  Dec(FUpdateCount);

  if FUpdateCount = 0 then
    SetUpdateState(False);
end;

procedure TTextEditorLines.SetRanges(const AIndex: Integer; const ARange: TTextEditorLinesRange);
begin
{$IFDEF TEXT_EDITOR_FMX_RANGE_CHECKS}
  if (AIndex < 0) or (AIndex >= FCount) then
    ListIndexOutOfBounds(AIndex);
{$ENDIF}

  FItems^[AIndex].Range := ARange;
end;

procedure TTextEditorLines.SetCapacity(AValue: Integer);
begin
  if AValue < Count then
    raise EListError.Create(STextEditorInvalidCapacity);

  if AValue <> FCapacity then
  begin
    ReallocMem(FItems, NativeInt(AValue) * NativeInt(TEXT_EDITOR_STRING_RECORD_SIZE));
    FCapacity := AValue;
  end;

  if (FCapacity > 0) and not Assigned(FItems) then
    OutOfMemoryError;
end;

procedure TTextEditorLines.SetCommaText(const AValue: string);
var
  LPValue: PChar;
  LDelimiter, LQuoteChar: Char;
  LText: string;
  LPStart: PChar;
begin
  BeginUpdate;
  try
    Clear;

    LPValue := PChar(AValue);

    while (LPValue^ in [#1..' ']) do
      LPValue := NextChar(LPValue);

    LDelimiter := ',';
    LQuoteChar := '"';

    while LPValue^ <> #0 do
    begin
      if (LPValue^ = LQuoteChar) and (LQuoteChar <> #0) then
        LText := AnsiExtractQuotedStr(LPValue, LQuoteChar)
      else
      begin
        LPStart := LPValue;

        while (LPValue^ > ' ') and (LPValue^ <> LDelimiter) do
          LPValue := NextChar(LPValue);

        SetString(LText, LPStart, LPValue - LPStart);
      end;

      Add(LText);

      while (LPValue^ in [#1..' ']) do
        LPValue := NextChar(LPValue);

      if LPValue^ = LDelimiter then
      begin
        LPStart := LPValue;

        if NextChar(LPStart)^ = #0 then
          Add('');

        repeat
          LPValue := NextChar(LPValue);
        until not (LPValue^ in [#1..' ']);
      end;
    end;
  finally
    EndUpdate;
  end;
end;

procedure TTextEditorLines.SetEncoding(const AValue: System.SysUtils.TEncoding);
begin
  FEncoding := AValue;

  SetUnknownCharHigh;
end;

procedure TTextEditorLines.SetTabWidth(const AValue: Integer);
begin
  if FTabWidth <> AValue then
  begin
    FTabWidth := AValue;
    FIndexOfLongestLine := -1;

    for var LIndex := 0 to FCount - 1 do
    with FItems^[LIndex] do
    begin
      ExpandedLength := -1;
      Exclude(Flags, sfHasNoTabs);
      Include(Flags, sfExpandedLengthUnknown);
    end;
  end;
end;

procedure TTextEditorLines.SetText(const AValue: string);
var
  LLength: Integer;
  LPValue, LPLastChar, LPStartValue: PChar;
begin
  if Assigned(FOnBeforeSetText) then
    FOnBeforeSetText(Self);

  BeginUpdate;
  try
    Clear;
    FIndexOfLongestLine := -1;

    LLength := AValue.Length;

    if LLength > 0 then
    begin
      LPValue := @AValue[1];
      LPLastChar := @AValue[LLength];

      while LPValue <= LPLastChar do
      begin
        LPStartValue := LPValue;

        while LPValue <= LPLastChar do
        if IsLineTerminatorCharacter(LPValue^) then
          Break
        else
          Inc(LPValue);

        if FCount = FCapacity then
          Grow;

        with FItems^[FCount] do
        begin
          Pointer(TextLine) := nil;

          if LPValue = LPStartValue then
            TextLine := ''
          else
            SetString(TextLine, LPStartValue, LPValue - LPStartValue);

          Range := nil;

          RangeDepth := 0;
          ExpandedLength := -1;
          Flags := [sfExpandedLengthUnknown];
          OriginalLineNumber := FCount;

          Inc(FCount);

          if LPValue^ = TControlCharacters.CarriageReturn then
          begin
            Inc(LPValue);
            Include(Flags, sfLineBreakCR);
          end;

          if LPValue^ = TControlCharacters.Linefeed then
          begin
            Inc(LPValue);
            Include(Flags, sfLineBreakLF);
          end;
        end;
      end;
    end;
  finally
    EndUpdate;
  end;

  if Assigned(FOnInserted) then
    FOnInserted(Self, 0, FCount);

  if Assigned(FOnChange) then
    FOnChange(Self);

  if Assigned(FOnAfterSetText) then
    FOnAfterSetText(Self);
end;

procedure TTextEditorLines.SetUpdateState(AUpdating: Boolean);
begin
  if AUpdating then
  begin
    if Assigned(FOnChanging) then
      FOnChanging(Self);
  end
  else
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

end.
