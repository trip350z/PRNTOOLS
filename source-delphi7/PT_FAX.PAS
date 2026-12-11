unit PT_FAX;

interface

uses
  Windows, SysUtils, Classes,
  Forms, Dialogs, Controls, StdCtrls, Buttons,
  ExtCtrls, Printers, ComObj, FAXCOMEXLib_TLB;

type
  TFaxError = class(Exception);

function FaxSend(FormatFName, DataFName: PChar; 
  FaxNumber: string; RecipientName: string = ''; 
  DocumentTitle: string = '';
  TMargin, LMargin, Source: Integer = 0): Boolean;

implementation

uses PT_D7Compat;

function FaxSend(FormatFName, DataFName: PChar; 
  FaxNumber: string; RecipientName: string = ''; 
  DocumentTitle: string = '';
  TMargin, LMargin, Source: Integer = 0): Boolean;
var
  FaxServer: IFaxServer2;
  FaxDocument: IFaxDocument2;
  JobIDs: OleVariant;
  Success: Boolean;
begin
  Result := False;
  
  try
    // Initialize COM
    CoInitialize(nil);
    try
      // Connect to the fax server
      FaxServer := CoFaxServer.Create;
      FaxServer.Connect('');
      
      // Create a new fax document
      FaxDocument := CoFaxDocument.Create;
      
      // Set document properties
      if DocumentTitle <> '' then
        FaxDocument.DocumentName := DocumentTitle
      else
        FaxDocument.DocumentName := 'PRNTOOL Fax Document';
        
      // If we have format file, set it as body (assuming it's a PDF or similar)
      if FormatFName <> nil then
      begin
        if string(FormatFName) <> '' then
          FaxDocument.Body := string(FormatFName);
      end;
      
      // Set data file path 
      if DataFName <> nil then
      begin
        if string(DataFName) <> '' then
          FaxDocument.Body := FaxDocument.Body + string(DataFName);
      end;
      
      // Add recipient information  
      with FaxDocument.Recipients.Add(FaxNumber, RecipientName) do
      begin
        // Additional properties can be set here if needed
      end;
      
      // Set sender information (optional)
      FaxDocument.Sender.Name := 'PRNTOOL Application';
      FaxDocument.Sender.FaxNumber := '';
      
      // Submit the fax using connected submit
      JobIDs := FaxDocument.ConnectedSubmit(FaxServer);
      
      Result := True;
    except
      on E: Exception do
        raise TFaxError.Create('Fax sending failed: ' + E.Message);
    end;
  finally
    CoUninitialize;
  end;
end;

end.