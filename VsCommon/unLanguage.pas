{*****
  ОПРЕДЕЛЕНИЕ СТРОК ПО ИХ ИДЕНТИФИКАТОРАМ, СОГЛАСНО ЗАДАННЫХ ЯЗЫКОВЫХ НАСТРОЕК
*****}

unit unLanguage;

interface

uses
  SysUtils, Classes, Windows, IniFiles;

type
  TLangController = class(TObject)
  public
    constructor Create(LangFileName: AnsiString);
    destructor Destroy; override;
  private
    FLangFile: TMemIniFile;                      //содержимое файла языковых настроек
    FSelectedLang: AnsiString;                   //краткое обозначение текущего используемого языка (RU, EN и т.д.)
    {Получение фразы с заданным идентификатором на текущем языке}
    function GetText(TextId: AnsiString): AnsiString;
  public
    {Обозначение текущего используемого языка}
    property SelectedLang: AnsiString read FSelectedLang write FSelectedLang;
    {Получение фразы с заданным идентификатором на текущем языке}
    property Text[TextId: AnsiString]: AnsiString read GetText; default;
  end;

var
  Global_Lang: TLangController = nil;

implementation

{***** TLangController *****}

constructor TLangController.Create(LangFileName: AnsiString);
begin
  inherited Create;
  try
    FLangFile := TMemIniFile.Create(LangFileName);
  except
    FLangFile := nil;
  end;
  FSelectedLang := 'RU';
end;

destructor TLangController.Destroy;
begin
  FLangFile.Free;
  inherited Destroy;
end;

{Получение фразы с заданным идентификатором на текущем языке}
function TLangController.GetText(TextId: AnsiString): AnsiString;
begin
  if FLangFile = nil then Result := ''
    else Result := FLangFile.ReadString(FSelectedLang, TextId, '');
  if Result = '' then Result := Format('??? [%s]', [TextId]);
end;

initialization
finalization
  Global_Lang.Free;

end.
