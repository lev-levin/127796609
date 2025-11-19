unit MainForm;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms, Dialogs, ComCtrls, StdCtrls, ExtCtrls, Menus, IniFiles,
  ShlObj,
  unConfigProject, unDeviceDriver, FrameEditConfigNode, unNodeLoader, unLanguage, ParentMainForm, ServiceForm;

const
  {Сообщение для взаимодействия окон, порождаемых библиотеками, с главным окном VibroConfig}
  //WParam - адрес расположения данных о взаимодействии
  //LParam - тип взаимодействия:
  //         0 - узнать координаты левого верхнего угла (WParam - PPoint)
  //         1 - узнать размеры (WParam - PSize)
  //         2 - создать сервисное окно и вернуть его хэндл (WParam - PHandle)
  //         3 - удалить сервисное окно (см. команды 2 и 3)
  //         4 - отобразить сервисное окно (см. команды 2 и 3; WParam - хэндл окна, которое необходимо разместить в сервисном окне)
  USR_MSG_VIBROCONFIG = WM_USER + 1968;

type
  TFormMain = class(TEmbeddedMainForm)
    tvConfig: TTreeView;
    pnConfig: TPanel;
    mmComment: TMemo;
    pnComment: TPanel;
    splConfig: TSplitter;
    pnValues: TPanel;
    tmCloseEditor: TTimer;
    mnuMain: TMainMenu;
    mnuSelectProject: TMenuItem;
    keyChangeProject: TMenuItem;
    dlgOpenProject: TOpenDialog;
    keySaveProject: TMenuItem;
    dlgSaveProject: TSaveDialog;
    popupTree: TPopupMenu;
    keySaveSettings: TMenuItem;
    dlgSaveSettings: TSaveDialog;
    dlgLoadSettings: TOpenDialog;
    keyLoadSettings: TMenuItem;
    tmUnexpectedClose: TTimer;
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure tvConfigExpanding(Sender: TObject; Node: TTreeNode; var AllowExpansion: Boolean);
    procedure tvConfigChange(Sender: TObject; Node: TTreeNode);
    procedure tvConfigChanging(Sender: TObject; Node: TTreeNode; var AllowChange: Boolean);
    procedure tmCloseEditorTimer(Sender: TObject);
    procedure keyChangeProjectClick(Sender: TObject);
    procedure keySaveProjectClick(Sender: TObject);
    procedure keySaveSettingsClick(Sender: TObject);
    procedure keyLoadSettingsClick(Sender: TObject);
    procedure tmUnexpectedCloseTimer(Sender: TObject);
  private
    FStartingDir: AnsiString;                    //каталог, из которого была запущена программа
    FConfigTree: TConfigTree;                    //дерево проекта
    FLibraryList: TStrings;                      //список загруженных драйверов устройств (с подключенными объектами TDevDriver);
    FNodeEditor: TFrEditCfgNode;                 //редактор параметров текущего выбранного узла дерева
    FDefaults: TStrings;                         //список строк, содержащий значения параметров по-умолчанию
    FChildMode: boolean;                         //режим работы программы в качестве дочернего окна RSP
    FUnexpectedError: AnsiString;                //сообщение об ошибке, вызвавшей неожиданное завершение работы приложения
    FProtectionList: TStrings;                   //список строк защиты от повторного запуска программы
    FServiceForm: TFormService;                  //форма, передаваемая библиотекам для их собственных целей
    {Установка заголовка главного окна приложения}
    procedure SetAppCaption(AppProtectionString: AnsiString);
    {Имя ini-файла со сведениями о текущем проекте программы}
    function ProjectIniFile: AnsiString;
    {Имя lng-файла языковых настроек программы}
    function ProjectLngFile: AnsiString;
    {Подготовка сведений о текущем проекте программы}
    procedure PrepareLastProject(PrjIniFile: AnsiString);
    {Проверка возможности запуска программы}
    function CheckLibsUsing: boolean;
    {Проверка сохранения данных текущего выбранного узла дерева}
    function CheckForDataStored: boolean;
    {Запрос на сохранение данных с сохранением в случае положительного ответа (возвращается true, если пользователь отменил действие)}
    function CancelIfNoSaving: boolean;
    {Удаление данных о загруженном проекте}
    procedure ClearSelectedProject;
    {Запуск программы без текущено проекта}
    procedure RunNoProjectMode;
    {Запуск программы с заданным текущим проектом}
    procedure RunSelectedProjectMode(ProjectFile: AnsiString);
    {Загрузка экранных координат окна приложения}
    procedure SelectFormPlace;
    {Сохранение экранных координат окна приложения}
    procedure SaveFormPlace;
    {Выбор языка программы}
    procedure SelectLanguage;
    {Загрузка последнего рабочего проекта}
    procedure SelectLastProject;
    {Проверка на равенство двух заданных элементов раздела проекта}
    function NodeElementsEqual(Item1, Item2: TNodeElement): boolean;
    {Поиск узла дерева формы, соответствующего заданному элементу раздела проекта}
    function FindNodeForElement(RootNode: TTreeNode; Item: TNodeElement): TTreeNode;
    {Построение списка узлов дерева, соответствующую секции проекта с заданным идентификатором}
    procedure BuildTreeSectionItems(SectionId: AnsiString; SectionRoot: TTreeNode);
    {Получение доступа к заданному драйверу устройства}
    function GetDeviceDriver(DrvPath: AnsiString): TDevDriver;
    {Чтение значения параметра по его идентификатору и навигационной информации}
    function ReadElementValue(NavyInfo: TStrings; ElementGUID: AnsiString; var ValueSize: integer): pointer;
    {Очистка прочитанного ранее значения параметра с заданным идентификатором}
    procedure FreeElementValue(NavyInfo: TStrings; ElementGUID: AnsiString; AValueRef: pointer);
    {Запись значения параметра по его идентификатору и навигационной информации}
    procedure WriteElementValue(NavyInfo: TStrings; ElementGUID: AnsiString; AValueRef: pointer);
    {Построение списка параметров для секции проекта с заданным идентификатором}
    procedure BuildTreeSectionParams(SectionId: AnsiString; NodeCaption: AnsiString; NavyInfo: TStrings);
    {Сохранение списка значений параметров по-умолчанию, построенного в процессе редактирования списка параметров секции проекта}
    procedure SaveDefaultParams(NavyInfo: TStrings);
    {Сохранение списка параметров для секции проекта с заданным идентификатором}
    procedure SaveTreeSectionParams(SectionId: AnsiString; NavyInfo: TStrings);
    {Построение списка параметров секции проекта с заданным идентификатором для сохранения настроек в файл}
    procedure BuildTreeSectionStoredValues(SectionNode: TTreeNode; SectionId: AnsiString; NavyInfo: TStrings);
    {Отображение комментария к заданному узлу дерева настроек}
    procedure ShowNodeComment(Node: TTreeNode);
    {Создание навигационной информации для заданного узла дерева настроек}
    function CreateNavigationInfo(Node: TTreeNode; DstStrings: TStrings): boolean;
    {Отображение набора значений параметров обрудования, связанных с заданным узлом дерева настроек}
    procedure ShowNodeValues(Node: TTreeNode);
    {Обновление набора значений параметров оборудования, связанных с заданным узлом дерева настроек}
    procedure UpdateNodeValues(Node: TTreeNode);
    {Сохранение набора значений параметров оборудования, связанных с заданным узлом дерева настроек}
    procedure SaveNodeValues(Node: TTreeNode);
      //
    {Обработка изменения значения параметра}
    procedure ValueChangedProcessor(ParamGUID: AnsiString; ParamValueRef: pointer);
    {Обработка запроса о положении окна}
    procedure WndPlaceProcessor(PlaceData: PPoint);
    {Обработка запроса о размере окна}
    procedure WndSizeProcessor(SizeData: PSize);
    {Обработка запроса хэндла сервисного окна}
    procedure WndFormHandleProcessor(FormHandle: PHandle);
    {Обработка запроса на удаление сервисного окна}
    procedure WndFreeProcessor;
    {Обработка запроса на отображение сервисного окна}
    procedure WndShowProcessor(ViewHandle: THandle);
      //
    {Обработчик сообщений от окон, создаваемых библиотеками}
    procedure Msg_VibroConfig_Processor(var Msg: TMessage); message USR_MSG_VIBROCONFIG;
  protected
      //определение абстрактных методов класса-предка
    {Текст родительского окна}
    function Srv_GetParentWindowText: AnsiString; override;
    {Специальные действия в случае независимого запуска программы}
    procedure Srv_DoIndependentActions; override;
    {Специальные действия в случае запуска программы в качестве дочернего окна}
    procedure Srv_DoChildModeActions; override;
  public
  end;

var
  FormMain: TFormMain;

implementation

{$R *.dfm}

{***** TFormMain *****}

{Установка заголовка главного окна приложения}
procedure TFormMain.SetAppCaption(AppProtectionString: AnsiString);
begin
  if AppProtectionString = '' then Caption := Global_Lang['TMainForm.Caption']
    else Caption := Format('%s: %s', [Global_Lang['TMainForm.Caption'],ExtractFileName(AppProtectionString)]);
  Application.Title := Caption;
end;

{Имя ini-файла со сведениями о текущем проекте программы}
function TFormMain.ProjectIniFile: AnsiString;
begin
  if ParamCount = 0 then Result := 'VibroConfig.ini'
    else Result := ParamStr(1);
end;

{Имя lng-файла языковых настроек программы}
function TFormMain.ProjectLngFile: AnsiString;
begin
  Result := 'VibroConfig.lng';
end;

{Подготовка сведений о текущем проекте программы}
procedure TFormMain.PrepareLastProject(PrjIniFile: AnsiString);
var vibroIni: TMemIniFile;
begin
  vibroIni := TMemIniFile.Create(Format('%s\%s', [ExtractFileDir(Application.ExeName),ProjectIniFile]));
  try
    vibroIni.WriteString('Config', 'PrjPath', PrjIniFile);
    vibroIni.UpdateFile;
  finally
    FreeAndNil(vibroIni);
  end;
end;

{Проверка возможности запуска программы}
function TFormMain.CheckLibsUsing: boolean;
var itemsCount: integer; id: AnsiString; devDrvName: AnsiString; devDrv: TDevDriver;
    msCount: integer; msValue: AnsiString; msHandle: HWND;
    i, j: integer;
begin
  Result := true;
  {Снимаем ранее установленную защиту от повторного запуска программы}
  for i := 0 to FProtectionList.Count - 1 do begin
    j := StrToInt(FProtectionList.ValueFromIndex[i]);
    CloseHandle(j);
  end;
  FProtectionList.Clear;
  {Создаем новую защиту от повторного запуска программы}
  itemsCount := FConfigTree.TreeItemsCount;
  for i := 0 to itemsCount - 1 do if Result then begin
    id := FConfigTree.TreeItemId[i];
    devDrvName := FConfigTree.ReadItemLibrary(id, true);
    if devDrvName <> '' then begin
      devDrv := GetDeviceDriver(devDrvName);
      msCount := devDrv.ProtectionStringsCount;
      for j := 0 to msCount - 1 do if Result then begin
        msValue := Format('\\.\mailslot\%s', [devDrv.ProtectionString[j]]);
        if FProtectionList.IndexOfName(msValue) = -1 then begin
          msHandle := CreateMailslot(PAnsiChar(msValue), 0, 0, nil);
          if msHandle = INVALID_HANDLE_VALUE then begin
            Result := false;
            FUnexpectedError := msValue;
          end
          else FProtectionList.Add(Format('%s=%u', [msValue,msHandle]));
        end;
      end;
    end;
  end;
  {Запуск программы возможен, если создание защиты от повторного запуска программы выполнено полностью}
  if Result and (FProtectionList.Count > 0) then SetAppCaption(FProtectionList.Names[0]);
end;

{Проверка сохранения данных текущего выбранного узла дерева}
function TFormMain.CheckForDataStored: boolean;
var saveNeeded: boolean;
    navyInfo, saveList: TStrings; drv: TDevDriver; i: integer;
begin
  try
    if FChildMode then Result := true
    else if FNodeEditor = nil then Result := true
    else begin
      navyInfo := nil; saveList := nil;
      try
        navyInfo := TStringList.Create;
        if not CreateNavigationInfo(tvConfig.Selected, navyInfo) then Result := true
        else begin
          drv := GetDeviceDriver(navyInfo[0]);
          saveList := FNodeEditor.CreateChangedParamList;
          saveNeeded := false;
          for i := 0 to saveList.Count - 1 do begin
            saveNeeded := saveNeeded or drv.GuidStorable[saveList[i]];
          end;
          Result := not saveNeeded;
        end;
      finally
        navyInfo.Free;
        saveList.Free;
      end;
    end;
  except
    on E: Exception do begin
      ShowMessage(Format('TFormMain.CheckForDataStored: %s', [E.Message]));
      Result := true;
    end;
  end;
end;

{Запрос на сохранение данных с сохранением в случае положительного ответа (возвращается true, если пользователь отменил действие)}
function TFormMain.CancelIfNoSaving: boolean;
begin
  case MessageDlg(Global_Lang['TFormMain.CheckForDataStored'], mtWarning, mbYesNoCancel, 0) of
    mrYes: begin
      SaveNodeValues(tvConfig.Selected);
      FreeAndNil(FNodeEditor);
      Result := false;
    end;
    mrNo: begin
      FreeAndNil(FNodeEditor);
      Result := false;
    end;
    else Result := true;
  end;
end;

{Удаление данных о загруженном проекте}
procedure TFormMain.ClearSelectedProject;
var i: integer;
begin
  for i := 0 to FLibraryList.Count - 1 do begin
    FLibraryList.Objects[i].Free;
  end;
  FLibraryList.Clear;
  tvConfig.Items.Clear;
end;

{Запуск программы без текущено проекта}
procedure TFormMain.RunNoProjectMode;
begin
  SetAppCaption('');
  mnuSelectProject.Caption := Global_Lang['TFormMain.mnuSelectProject[0]'];
  keyChangeProject.Caption := Global_Lang['TFormMain.keyChangeProject[0]'];
end;

{Запуск программы с заданным текущим проектом}
procedure TFormMain.RunSelectedProjectMode(ProjectFile: AnsiString);
begin
  mnuSelectProject.Caption := Format(Global_Lang['TFormMain.mnuSelectProject[1]'], [ProjectFile]);
  keyChangeProject.Caption := Global_Lang['TFormMain.keyChangeProject[1]'];
  ClearSelectedProject;
  if not FConfigTree.LoadProject(ProjectFile) then Exit;
  if CheckLibsUsing then begin
    BuildTreeSectionItems('#main', nil);
    tvConfig.SetFocus;
    if tvConfig.Items.Count > 0 then tvConfig.Items[0].Selected := true;
  end
  else tmUnexpectedClose.Enabled := true;
end;

{Загрузка экранных координат окна приложения}
procedure TFormMain.SelectFormPlace;
var vibroIni: TMemIniFile;
begin
  vibroIni := TMemIniFile.Create(Format('%s\%s', [ExtractFileDir(Application.ExeName),ProjectIniFile]));
  try
    Left := vibroIni.ReadInteger('Config', 'Left', 0);
    Top := vibroIni.ReadInteger('Config', 'Top', 0);
    finally vibroIni.Free;
  end;
end;

{Сохранение экранных координат окна приложения}
procedure TFormMain.SaveFormPlace;
var vibroIni: TMemIniFile;
begin
  vibroIni := TMemIniFile.Create(Format('%s\%s', [ExtractFileDir(Application.ExeName),ProjectIniFile]));
  try
    vibroIni.WriteInteger('Config', 'Left', Left);
    vibroIni.WriteInteger('Config', 'Top', Top);
    vibroIni.UpdateFile;
    finally vibroIni.Free;
  end;
end;

{Выбор языка программы}
procedure TFormMain.SelectLanguage;
var vibroIni: TMemIniFile;
begin
  Global_Lang := TLangController.Create(ProjectLngFile);
  vibroIni := TMemIniFile.Create(Format('%s\%s', [ExtractFileDir(Application.ExeName),ProjectIniFile]));
  try
    Global_Lang.SelectedLang := vibroIni.ReadString('Config', 'Language', 'RU');
    finally FreeAndNil(vibroIni);
  end;
  mnuSelectProject.Caption := Global_Lang['TFormMain.mnuSelectProject[0]'];
  keyChangeProject.Caption := Global_Lang['TFormMain.keyChangeProject[0]'];
  keySaveProject.Caption := Global_Lang['TFormMain.keySaveProject'];
  keySaveSettings.Caption := Global_Lang['TFormMain.keySaveSettings'];
  keyLoadSettings.Caption := Global_Lang['TFormMain.keyLoadSettings'];
  dlgOpenProject.Title := Global_Lang['TFormMain.dlgOpenProject'];
  dlgSaveProject.Title := Global_Lang['TFormMain.dlgSaveProject'];
  dlgLoadSettings.Title := Global_Lang['TFormMain.dlgLoadSettings'];
  dlgSaveSettings.Title := Global_Lang['TFormMain.dlgSaveSettings'];
end;

{Загрузка последнего рабочего проекта}
procedure TFormMain.SelectLastProject;
var vibroIni: TMemIniFile; prjPath: AnsiString;
begin
  FDefaults.Clear;
  vibroIni := TMemIniFile.Create(Format('%s\%s', [ExtractFileDir(Application.ExeName),ProjectIniFile]));
  try
    prjPath := vibroIni.ReadString('Config', 'PrjPath', '');
    if prjPath = '' then RunNoProjectMode
    else if not FileExists(prjPath) then RunNoProjectMode
    else RunSelectedProjectMode(prjPath);
  finally
    FreeAndNil(vibroIni);
  end;
end;

{Проверка на равенство двух заданных элементов раздела проекта}
function TFormMain.NodeElementsEqual(Item1, Item2: TNodeElement): boolean;
var i: integer;
begin
  if Item1.ElementId <> Item2.ElementId then Result := false                        //два элемента проекта считаются равными когда совпадают
  else if Item1.NodeId <> Item2.NodeId then Result := false                         //их идентификаторы, идентификаторы содержащих их
  else if Item1.ElementNavy.Count <> Item2.ElementNavy.Count then Result := false   //элементов, и их навигационные метки
  else begin
    Result := true;
    for i := 0 to Item1.ElementNavy.Count - 1 do if Result then begin
      if Item1.ElementNavy[i] <> Item2.ElementNavy[i] then Result := false;
    end;
  end;
end;

{Поиск узла дерева формы, соответствующего заданному элементу раздела проекта}
function TFormMain.FindNodeForElement(RootNode: TTreeNode; Item: TNodeElement): TTreeNode;
var i: integer; nodeItem: TNodeElement;
    tmpBool: boolean;
begin
  Result := nil;
  tvConfigExpanding(tvConfig, RootNode, tmpBool);
  for i := 0 to RootNode.Count - 1 do if Result = nil then begin
    nodeItem := RootNode.Item[i].Data;
    if nodeItem = nil then Continue;
    if NodeElementsEqual(nodeItem, Item) then Result := RootNode.Item[i];
  end;
end;

{Построение списка узлов дерева, соответствующую секции проекта с заданным идентификатором}
procedure TFormMain.BuildTreeSectionItems(SectionId: AnsiString; SectionRoot: TTreeNode);
var lst: TList;
    i: integer; sectionItem: TNodeElement; sectionNode: TTreeNode;
begin
  lst := FConfigTree.CreateItemList(SectionId);
  if lst = nil then Exit;
  try
    for i := 0 to lst.Count - 1 do begin
      sectionItem := lst[i];
      if FConfigTree.ElementIsGroup(sectionItem) then begin
        sectionNode := tvConfig.Items.AddChild(SectionRoot, sectionItem.ElementText);
        sectionNode.HasChildren := FConfigTree.HasChildElements(sectionItem);
        sectionNode.Data := lst[i];
      end
      else begin
        sectionItem.Free;
      end;
    end;
  finally
    FreeAndNil(lst);
  end;
end;

{Получение доступа к заданному драйверу устройства}
function TFormMain.GetDeviceDriver(DrvPath: AnsiString): TDevDriver;
var drvIdx: integer;
begin
  drvIdx := FLibraryList.IndexOf(DrvPath);
  if drvIdx = -1 then drvIdx := FLibraryList.AddObject(DrvPath, TDevDriver.Create(DrvPath, Handle));
  Result := FLibraryList.Objects[drvIdx] as TDevDriver;
end;

{Чтение значения параметра по его идентификатору и навигационной информации}
function TFormMain.ReadElementValue(NavyInfo: TStrings; ElementGUID: AnsiString; var ValueSize: integer): pointer;
var drv: TDevDriver;
begin
  drv := GetDeviceDriver(NavyInfo[0]);
  Result := drv.ReadValue(ElementGUID, NavyInfo, ValueSize);
end;

{Очистка прочитанного ранее значения параметра с заданным идентификатором}
procedure TFormMain.FreeElementValue(NavyInfo: TStrings; ElementGUID: AnsiString; AValueRef: pointer);
var drv: TDevDriver;
begin
  drv := GetDeviceDriver(NavyInfo[0]);
  drv.FreeValue(ElementGUID, AValueRef);
end;

{Запись значения параметра по его идентификатору и навигационной информации}
procedure TFormMain.WriteElementValue(NavyInfo: TStrings; ElementGUID: AnsiString; AValueRef: pointer);
var drv: TDevDriver;
begin
  {Получаем доступ к драйверу устройства}
  drv := GetDeviceDriver(NavyInfo[0]);
  {Выполняем сохранение значения параметра}
  drv.WriteValue(ElementGUID, NavyInfo, AValueRef);
end;

{Построение списка параметров для секции проекта с заданным идентификатором}
procedure TFormMain.BuildTreeSectionParams(SectionId: AnsiString; NodeCaption: AnsiString; NavyInfo: TStrings);
var lst: TList;
    i, valueSize: integer; sectionItem: TNodeElement; itemValueRef: pointer;
begin
  FreeAndNil(FNodeEditor);
  {Получаем список описателей всех элементов заданной секции (TNodeElement)}
  lst := FConfigTree.CreateItemList(SectionId);
  try
    if lst = nil then Exit;
    {Создаем фрейм, на котором будем размещать дочерние фреймы установки значений элементов заданной секции}
    FNodeEditor := TFrEditCfgNode.Create(Self, FConfigTree);
    FNodeEditor.Parent := pnValues;
    FNodeEditor.Align := alClient;
    FNodeEditor.EditedNodeName := NodeCaption;
    FNodeEditor.OnNodeValueChanged := ValueChangedProcessor;
    {Выполняем создание и размещение фреймов установки значений элементов заданной секции}
    for i := lst.Count - 1 downto 0 do begin     //для каждого описателя элемента секции, являющегося значением
      sectionItem := lst[i];
      if FConfigTree.ElementIsValue(sectionItem) then begin
        itemValueRef := ReadElementValue(NavyInfo, sectionItem.ElementId, valueSize);
        try
          FNodeEditor.AppendFrameForElement(sectionItem, itemValueRef, 0);
          finally FreeElementValue(NavyInfo, sectionItem.ElementId, itemValueRef);
        end;
      end
      else begin
        sectionItem.Free;
      end;
    end;
  finally
    FreeAndNil(lst);
  end;
end;

{Сохранение списка значений параметров по-умолчанию, построенного в процессе редактирования списка параметров секции проекта}
procedure TFormMain.SaveDefaultParams(NavyInfo: TStrings);
var drv: TDevDriver; i: integer;
    guidStr, valueStr: AnsiString; defaultRef: pointer; defaultSize: integer;
begin
  drv := GetDeviceDriver(NavyInfo[0]);
  for i := 0 to FDefaults.Count - 1 do begin
    guidStr := FDefaults.Names[i];
    valueStr := FDefaults.ValueFromIndex[i];
    defaultRef := drv.TranslateValueStr(guidStr, NavyInfo, valueStr, defaultSize);
    if defaultRef = nil then Continue;
    try
      drv.WriteValue(guidStr, NavyInfo, defaultRef);
      finally drv.FreeValue(guidStr, defaultRef);
    end;
  end;
end;

{Сохранение списка параметров для секции проекта с заданным идентификатором}
procedure TFormMain.SaveTreeSectionParams(SectionId: AnsiString; NavyInfo: TStrings);
var lst: TList;
    i: integer; sectionItem: TNodeElement; itemValueRef: pointer;
    drv: TDevDriver;
begin
  drv := GetDeviceDriver(NavyInfo[0]);
  lst := FConfigTree.CreateItemList(SectionId);
  if lst = nil then Exit;
  try
    for i := 0 to lst.Count - 1 do begin
      sectionItem := lst[i];
      if FConfigTree.ElementIsValue(sectionItem) then begin
        itemValueRef := FNodeEditor.ParamValueRef[sectionItem.ElementId];
        try
          WriteElementValue(NavyInfo, sectionItem.ElementId, itemValueRef);
          finally FNodeEditor.FreeParamValueRef(sectionItem.ElementId, itemValueRef);
        end;
      end
      else begin
        sectionItem.Free;
      end;
    end;
    drv.Commit(NavyInfo);
  finally
    FreeAndNil(lst);
  end;
end;

{Построение списка параметров секции проекта с заданным идентификатором для сохранения настроек в файл}
procedure TFormMain.BuildTreeSectionStoredValues(SectionNode: TTreeNode; SectionId: AnsiString; NavyInfo: TStrings);
var lst: TList; i: integer; sectionItem: TNodeElement; itemValueRef: pointer;
    childNode: TTreeNode; childNavyInfo: TStrings; valueSize: integer;
begin
  {Получаем список описателей всех элементов заданной секции (TNodeElement)}
  lst := FConfigTree.CreateItemList(SectionId);
  if lst = nil then Exit;
  {Для каждого описателя элемента заданной секции}
  for i := 0 to lst.Count - 1 do begin
    sectionItem := lst[i];
    {Если текущий элемент является значением}
    if FConfigTree.ElementIsValue(sectionItem) then begin
      itemValueRef := ReadElementValue(NavyInfo, sectionItem.ElementId, valueSize);             //получаем из драйвера устройства ссылку на
      try                                                                                       //значение параметра, и передаем все данные о
        if ValueSize > 0 then                                                                   //параметре для сохранения
          Global_NodeLoader.AppendStoredItem(sectionItem.ElementId, NavyInfo, itemValueRef, valueSize); 
        finally FreeElementValue(NavyInfo, sectionItem.ElementId, itemValueRef);
      end;
    end
    {Если текущий элемент является секцией проекта}
    else begin
      childNode := FindNodeForElement(SectionNode, sectionItem);                                //добавляем к сохраняемым параметрам все
      childNavyInfo := TStringList.Create;                                                      //значения параметров, размещенных в текущей
      try                                                                                       //секции проекта
        if not CreateNavigationInfo(childNode, childNavyInfo) then
          raise Exception.CreateFmt(Global_Lang['TFormMain.BuildTreeSectionStoredValues'], [childNode.Text]);
        BuildTreeSectionStoredValues(childNode, sectionItem.ElementId, childNavyInfo);
        finally FreeAndNil(childNavyInfo);
      end;
    end;
  end;
end;

{Отображение комментария к заданному узлу дерева настроек}
procedure TFormMain.ShowNodeComment(Node: TTreeNode);
begin
  mmComment.Lines.Clear;
  mmComment.Lines.Add(TNodeElement(Node.Data).ElementComment);
end;

{Создание навигационной информации для заданного узла дерева настроек}
function TFormMain.CreateNavigationInfo(Node: TTreeNode; DstStrings: TStrings): boolean;
var nodeElement: TNodeElement; libInfo: AnsiString;
    i: integer;
begin
  DstStrings.Clear;
  Result := false;
  while Assigned(Node) and (not Result) do begin
    nodeElement := Node.Data;
    for i := nodeElement.ElementNavy.Count - 1 downto 0 do DstStrings.Insert(0, nodeElement.ElementNavy[i]);
    libInfo := FConfigTree.ReadItemLibrary(nodeElement.ElementId, true);
    if libInfo = '' then Node := Node.Parent     //если разделу в проекте не сопоставлена библиотека - продолжаем создание вверх по дереву
    else begin                                   //если разделу в проекте сопоставлена библиотека
      DstStrings.Insert(0, libInfo);             //  добавляем сопоставленную библиотеку к навигационной информации
      Result := true;                            //  и завершаем создание
    end;
  end;
end;

{Отображение набора значений параметров обрудования, связанных с заданным узлом дерева настроек}
procedure TFormMain.ShowNodeValues(Node: TTreeNode);
var navyInfo: TStrings;
begin
  navyInfo := TStringList.Create;
  try
    if not CreateNavigationInfo(Node, navyInfo) then raise Exception.CreateFmt(Global_Lang['TFormMain.ShowNodeValues'], [Node.Text]);
    BuildTreeSectionParams(TNodeElement(Node.Data).ElementId, Node.Text, navyInfo);
    finally FreeAndNil(navyInfo);
  end;
end;

{Обновление набора значений параметров оборудования, связанных с заданным узлом дерева настроек}
procedure TFormMain.UpdateNodeValues(Node: TTreeNode);
var navyInfo: TStrings;
    nodeElement, sectionItem: TNodeElement; lst: TList;
    i, valueSize: integer;
    itemValueRef: pointer;
begin
  nodeElement := Node.Data;
  lst := FConfigTree.CreateItemList(nodeElement.ElementId);
  navyInfo := nil;
  if lst = nil then Exit;
  try
    navyInfo := TStringList.Create;
    if not CreateNavigationInfo(Node, navyInfo) then raise Exception.CreateFmt(Global_Lang['TFormMain.UpdateNodeValues'], [Node.Text]);
    for i := 0 to lst.Count - 1 do begin
      sectionItem := lst[i];
      if FConfigTree.ElementIsValue(sectionItem) then begin
        itemValueRef := ReadElementValue(navyInfo, sectionItem.ElementId, valueSize);
        try
          FNodeEditor.UpdateFrameForElement(sectionItem, itemValueRef);
          finally FreeElementValue(navyInfo, sectionItem.ElementId, itemValueRef);
        end;
      end;
    end;
  finally
    for i := 0 to lst.Count - 1 do TNodeElement(lst[i]).Free;
    FreeAndNil(lst);
    FreeAndNil(navyInfo);
  end;
end;

{Сохранение набора значений параметров оборудования, связанных с заданным узлом дерева настроек}
procedure TFormMain.SaveNodeValues(Node: TTreeNode);
var navyInfo: TStrings;
begin
  navyInfo := TStringList.Create;
  try
    if not CreateNavigationInfo(Node, navyInfo) then raise Exception.CreateFmt(Global_Lang['TFormMain.SaveNodeValues'], [Node.Text]);
    {Сначала выполняется сохранение значений параметров по-умолчанию}
    SaveDefaultParams(navyInfo);
    {Затем выполняется сохранение значений параметров, измененных пользователем (т.о. если пользователь изменял значение параметра
     по-умолчанию, то это изменение будет сохранено)}
    SaveTreeSectionParams(TNodeElement(Node.Data).ElementId, navyInfo);
    finally FreeAndNil(navyInfo);
  end;
end;

{Обработка изменения значения параметра}
procedure TFormMain.ValueChangedProcessor(ParamGUID: AnsiString; ParamValueRef: pointer);
var drv: TDevDriver; navyInfo: TStrings;
    guidStr, valueStr: AnsiString; valueDefaults: TStrings; i: integer;
    defaultRef: pointer; defaultSize: integer;
begin
  navyInfo := nil; valueDefaults := nil;
  try
    navyInfo := TStringList.Create;
    CreateNavigationInfo(tvConfig.Selected, navyInfo);
    {Получаем доступ к драйверу устройства}
    drv := GetDeviceDriver(navyInfo[0]);
    {Строим список с настройками по-умолчанию для заданного значения параметра}
    valueDefaults := TStringList.Create;
    valueStr := drv.ParamValueStr(ParamGUID, navyInfo, ParamValueRef);
    if valueStr = '' then Exit;
    FConfigTree.GetDefaults(ParamGUID, valueStr, valueDefaults);
    if valueDefaults.Count = 0 then Exit;
    if MessageDlg(Global_Lang['TFormMain.ValueChangedProcessor'], mtConfirmation, [mbYes,mbNo], -1) = mrNo then Exit;
    {Обрабатываем созданный список настроек по-умолчанию}
    for i := 0 to valueDefaults.Count - 1 do begin                                       //для каждого элемента списка настроек по-
      FDefaults.Add(valueDefaults[i]);                                                   //умолчанию: сохраняем его для последующего
      guidStr := valueDefaults.Names[i];                                                 //применения по кнопке "Применить" редактора
      valueStr := valueDefaults.ValueFromIndex[i];                                       //параметров текущего узла дерева, и отображаем
      defaultRef := drv.TranslateValueStr(guidStr, navyInfo, valueStr, defaultSize);     //новое значение параметра в редакторе параметров
      if Assigned(defaultRef) then begin                                                 //текущего узла дерева
        try
          FNodeEditor.ChangeParamValue(guidStr, defaultRef);
          finally drv.FreeValue(guidStr, defaultRef);
        end;
      end;
    end;
  finally
    navyInfo.Free;
    valueDefaults.Free;
  end;
end;

{Обработка запроса о положении окна}
procedure TFormMain.WndPlaceProcessor(PlaceData: PPoint);
begin
  PlaceData^.X := Left;
  PlaceData^.Y := Top;
end;

{Обработка запроса о размере окна}
procedure TFormMain.WndSizeProcessor(SizeData: PSize);
begin
  SizeData^.cx := Width;
  SizeData^.cy := Height;
end;

{Обработка запроса хэндла сервисного окна}
procedure TFormMain.WndFormHandleProcessor(FormHandle: PHandle);
begin
  FServiceForm := TFormService.Create(Self);
  FormHandle^ := FServiceForm.Handle;
end;

{Обработка запроса на удаление сервисного окна}
procedure TFormMain.WndFreeProcessor;
begin
  FreeAndNil(FServiceForm);
end;

{Обработка запроса на отображение сервисного окна}
procedure TFormMain.WndShowProcessor(ViewHandle: THandle);
var r: TRect;
begin
  GetWindowRect(ViewHandle, r);
  FServiceForm.ClientWidth := r.Right - r.Left;
  FServiceForm.ClientHeight := r.Bottom - r.Top;
  Windows.SetParent(ViewHandle, FServiceForm.Handle);
  FServiceForm.Left := Left + (Width - FServiceForm.Width) div 2;
  FServiceForm.Top := Top + (Height - FServiceForm.Height) div 2;
  Hide;
  FServiceForm.ShowModal;
  Show;
end;

{Обработчик сообщений от окон, создаваемых библиотеками}
procedure TFormMain.Msg_VibroConfig_Processor(var Msg: TMessage);
var s: pointer;
begin
  s := pointer(Msg.WParam);
  case Msg.LParam of
    0: WndPlaceProcessor(s);
    1: WndSizeProcessor(s);
    2: WndFormHandleProcessor(s);
    3: WndFreeProcessor;
    4: WndShowProcessor(Msg.WParam);
  end;
  Msg.Result := USR_MSG_VIBROCONFIG;
end;

{Текст родительского окна}
function TFormMain.Srv_GetParentWindowText: AnsiString;
begin
  Result := 'VibroConfig_Parent';
end;

{Специальные действия в случае независимого запуска программы}
procedure TFormMain.Srv_DoIndependentActions;
begin
  FChildMode := false;
  SetWindowPos(Handle, HWND_TOPMOST, 0, 0, 0, 0, SWP_NOMOVE + SWP_NOSIZE + SWP_SHOWWINDOW);
end;

{Специальные действия в случае запуска программы в качестве дочернего окна}
procedure TFormMain.Srv_DoChildModeActions;
begin
  FChildMode := true;
end;

procedure TFormMain.FormShow(Sender: TObject);
begin
  FStartingDir := GetCurrentDir;
  SetCurrentDir(ExtractFileDir(Application.ExeName));
  FNodeEditor := nil;
  FDefaults := TStringList.Create;
  FLibraryList := TStringList.Create;
  FConfigTree := TConfigTree.Create;
  FProtectionList := TStringList.Create;
  FServiceForm := nil;
  SelectFormPlace;
  SelectLanguage;
  SelectLastProject;
  OnShow := nil;
end;

procedure TFormMain.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  tmCloseEditor.Enabled := false;
  if not CheckForDataStored then begin
    if CancelIfNoSaving then Action := caNone;
  end;
  if Action <> caNone then begin
    tvConfig.OnChanging := nil;
    tvConfig.OnChange := nil;
    ClearSelectedProject;
    FreeAndNil(FServiceForm);
    FreeAndNil(FProtectionList);
    FreeAndNil(FLibraryList);
    FreeAndNil(FDefaults);
    FreeAndNil(FConfigTree);
    SaveFormPlace;
  end;
  SetCurrentDir(FStartingDir);
  tmCloseEditor.Enabled := (Action = caNone);
end;

procedure TFormMain.tvConfigExpanding(Sender: TObject; Node: TTreeNode; var AllowExpansion: Boolean);
begin
  if Node.HasChildren and (Node.Count = 0) then BuildTreeSectionItems(TNodeElement(Node.Data).ElementId, Node);
end;

procedure TFormMain.tvConfigChange(Sender: TObject; Node: TTreeNode);
begin
  FDefaults.Clear;
  ShowNodeComment(Node);
  ShowNodeValues(Node);
end;

procedure TFormMain.tvConfigChanging(Sender: TObject; Node: TTreeNode; var AllowChange: Boolean);
begin
  if not CheckForDataStored then begin
    if CancelIfNoSaving then AllowChange := false;
  end;
end;

procedure TFormMain.tmCloseEditorTimer(Sender: TObject);
begin
  if FNodeEditor = nil then Exit;
  try
    case FNodeEditor.ModalResult of
      mrOk: begin
        if FNodeEditor.ParamsChanged then begin
          Screen.Cursor := crHourGlass;
          try
            SaveNodeValues(tvConfig.Selected);
            UpdateNodeValues(tvConfig.Selected);
            if not CheckLibsUsing then tmUnexpectedClose.Enabled := true;
          finally
            Screen.Cursor := crDefault;
          end;
        end;
      end;
      else Exit;
    end;
  except
    tmCloseEditor.Enabled := false;
    raise;
  end;
end;

procedure TFormMain.keyChangeProjectClick(Sender: TObject);
begin
  if not dlgOpenProject.Execute then Exit;
  PrepareLastProject(dlgOpenProject.FileName);
  SelectLastProject;
end;

procedure TFormMain.keySaveProjectClick(Sender: TObject);
begin
  if not dlgSaveProject.Execute then Exit;
  FConfigTree.SaveProject(dlgSaveProject.FileName);
  PrepareLastProject(dlgSaveProject.FileName);
  SelectLastProject;
end;

procedure TFormMain.keySaveSettingsClick(Sender: TObject);
var node: TTreeNode; navyInfo: TStrings;
begin
  node := tvConfig.Selected;
  if node = nil then Exit;
  if not dlgSaveSettings.Execute then Exit;
  navyInfo := TStringList.Create;
  try
    if not CreateNavigationInfo(node, navyInfo) then raise Exception.CreateFmt(Global_Lang['TFormMain.keySaveSettingsClick[0]'], [node.Text]);
    BuildTreeSectionStoredValues(node, TNodeElement(node.Data).ElementId, navyInfo);
    finally FreeAndNil(navyInfo);
  end;
  Global_NodeLoader.SaveStoredItems(dlgSaveSettings.FileName);
  ShowMessage(Format(Global_Lang['TFormMain.keySaveSettingsClick[1]'], [dlgSaveSettings.FileName]));
end;

procedure TFormMain.keyLoadSettingsClick(Sender: TObject);
var node: TTreeNode; i: integer;
    paramId: AnsiString; navyInfo: TStrings; valueRef: pointer;
begin
  node := tvConfig.Selected;
  if node = nil then Exit;
  if not dlgLoadSettings.Execute then Exit;
  Global_NodeLoader.LoadStoredItems(dlgLoadSettings.FileName);
  for i := 0 to Global_NodeLoader.ItemsCount - 1 do begin
    navyInfo := nil;
    try
      Global_NodeLoader.DecodeParamValue(i, paramId, navyInfo, valueRef);
      WriteElementValue(navyInfo, paramId, valueRef);
      finally navyInfo.Free;
    end;
  end;
  ShowNodeValues(node);
  ShowMessage(Format(Global_Lang['TFormMain.keyLoadSettingsClick'], [dlgLoadSettings.FileName]));
end;

procedure TFormMain.tmUnexpectedCloseTimer(Sender: TObject);
var errMsg: AnsiString;
begin
  tmUnexpectedClose.Enabled := false;
  errMsg := Format(Global_Lang['TFormMain.tmUnexpectedCloseTimer'], [ExtractFileName(FUnexpectedError)]);
  ShowMessage(errMsg);
  Close;
end;

end.

