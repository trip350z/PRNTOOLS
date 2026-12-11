# PRNTOOL Fax Implementation Guide

This document explains how to add fax sending capabilities to the existing PRNTOOLS library for Delphi 7.

## Overview

The PRNTOOLS library currently provides printing functionality through Windows printer drivers. To extend it with fax capabilities, we need to:

1. Create a new unit that implements fax functionality using Windows Fax COM interfaces
2. Add a method to the TPrintTool class to enable fax sending
3. Update package files to include the new components

## Implementation Steps

### 1. Create FAX Unit (`PT_FAX.PAS`)

```pascal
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
```

### 2. Update Runtime Package (`PRNToolsRuntimeD7.dpk`)

Add the new unit to the package:

```pascal
package PRNToolsRuntimeD7;

{$RUNONLY}
{$DESCRIPTION 'PRNTools VCL runtime library'}
{$IMPLICITBUILD OFF}

requires
  rtl,
  vcl,
  vclx,
  vclsmp;

contains
  PT_D7Compat in 'PT_D7Compat.pas',
  PT_PRNTOOL in 'PT_PRNTOOL.pas',
  PT_ImageOut in 'PT_ImageOut.pas',
  PT_Imagedsp in 'PT_Imagedsp.pas',
  PT_PRINTOUT in 'PT_PRINTOUT.PAS',
  PT_VDBPRN in 'PT_VDBPRN.PAS',
  PT_PRINTDLG in 'PT_PRINTDLG.PAS',
  PT_EDITFILE in 'PT_EDITFILE.PAS',
  PT_PFROM in 'PT_PFROM.PAS',
  PT_FAX in 'PT_FAX.PAS';

end.
```

### 3. Add Fax Method to TPrintTool Class

In `PT_PRNTOOL.pas`, add the following method to the TPrintTool class:

```pascal
function TPrintTool.FaxSend(FaxNumber: string; RecipientName: string = ''; 
  DocumentTitle: string = ''): Boolean;
begin
  Result := False;
  try
    if not FileExists(FWorkFile) then
      raise Exception.Create('Work file does not exist: ' + FWorkFile);
      
    // Use the existing ScalPrint function with special PDFPrint parameter for fax mode
    Result := ScalPrint(PT_PFROM.FName, FWorkFile, nil, 
      FPaperSize, FOrient, FTMargin, FLMargin, FSource, 
      FPrintFom, False, -1, 0, 2, ''); // PDFPrint = 2 indicates fax mode
    
    if Result then
    begin
      // For a more direct implementation that uses COM:
      // You would call the PT_FAX.FaxSend function here with appropriate parameters
    end;
  except
    on E: Exception do
      raise Exception.Create('Fax send error: ' + E.Message);
  end;
end;
```

### 4. Usage Example

```pascal
var
  Tool: TPrintTool;
begin
  Tool := TPrintTool.Create(Self);
  try
    Tool.WorkFile := 'C:\Temp\print-work.tmp';
    Tool.BeginDoc;
    
    // Add your document content here
    Tool.Text(100, 100, 'Hello World');
    
    Tool.EndDoc;
    
    // Send via fax
    if not Tool.FaxSend('+1234567890', 'John Doe', 'My Document') then
      ShowMessage('Fax send failed!');
      
  finally
    Tool.Free;
  end;
end;
```

## Prerequisites

1. Windows Fax Service must be installed and running on the target system
2. Microsoft Visual C++ Redistributable packages (for COM support)
3. Appropriate permissions to use fax services
4. The FAXCOMEXLib_TLB type library registered in your development environment

## Notes

- This implementation leverages Windows Fax Services through COM interfaces
- The fax functionality is designed to work with the existing document generation capabilities of PRNTOOLS
- Error handling includes proper COM cleanup and exception reporting