unit PT_FomPDF;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses Classes, SysUtils, Graphics, PT_FomJob;

procedure ExportFomPDF(Job: TFomJob; const FileName: string; DPI: Integer);

implementation

uses IntfGraphics, FPImage, ZStream;

procedure ExportFomPDF(Job: TFomJob; const FileName: string; DPI: Integer);
var Output,Compressed: TMemoryStream; Bitmap: TBitmap; Image: TLazIntfImage;
  Zip: TCompressionStream; Offsets: array of Int64; Page,I,X,Y,ID,Count: Integer;
  Color: TFPColor; Row: array of Byte; Children,Commands: RawByteString;
  XRef: Int64; FormatSettings: TFormatSettings; Width,Height: string;
  procedure Write(const Value: RawByteString);
  begin if Value<>'' then Output.WriteBuffer(Value[1],Length(Value)); end;
  procedure StartObject(Number: Integer);
  begin Offsets[Number]:=Output.Position; Write(IntToStr(Number)+' 0 obj'#10); end;
  procedure EndObject;
  begin Write(#10'endobj'#10); end;
begin
  if FileName='' then raise Exception.Create('PDF filename is empty.');
  Output:=TMemoryStream.Create; Compressed:=TMemoryStream.Create; Bitmap:=TBitmap.Create;
  try
    Count:=Job.PageCount; SetLength(Offsets,3+Count*3);
    Write('%PDF-1.4'#10'%'+#$E2#$E3#$CF#$D3+#10);
    FormatSettings:=DefaultFormatSettings; FormatSettings.DecimalSeparator:='.';
    Width:=FormatFloat('0.###',Job.Width10*72/254,FormatSettings);
    Height:=FormatFloat('0.###',Job.Height10*72/254,FormatSettings); Children:='';
    for Page:=1 to Count do
    begin
      Job.RenderBitmap(Bitmap,Page,DPI);
      Compressed.Clear; Image:=Bitmap.CreateIntfImage;
      try
        Zip:=TCompressionStream.Create(clDefault,Compressed);
        try
          SetLength(Row,Bitmap.Width*3);
          for Y:=0 to Bitmap.Height-1 do
          begin
            for X:=0 to Bitmap.Width-1 do
            begin
              Color:=Image.Colors[X,Y]; Row[X*3]:=Color.Red shr 8;
              Row[X*3+1]:=Color.Green shr 8; Row[X*3+2]:=Color.Blue shr 8;
            end;
            Zip.WriteBuffer(Row[0],Length(Row));
          end;
        finally Zip.Free; end;
      finally Image.Free; end;
      ID:=3+(Page-1)*3; Children:=Children+IntToStr(ID)+' 0 R ';
      StartObject(ID);
      Write('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 '+Width+' '+Height+'] '+
        '/Resources << /XObject << /Im0 '+IntToStr(ID+1)+' 0 R >> >> /Contents '+IntToStr(ID+2)+' 0 R >>'); EndObject;
      StartObject(ID+1);
      Write('<< /Type /XObject /Subtype /Image /Width '+IntToStr(Bitmap.Width)+' /Height '+IntToStr(Bitmap.Height)+
        ' /ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /FlateDecode /Length '+IntToStr(Compressed.Size)+' >>'#10'stream'#10);
      Output.WriteBuffer(Compressed.Memory^,Compressed.Size); Write(#10'endstream'); EndObject;
      Commands:='q '+Width+' 0 0 '+Height+' 0 0 cm /Im0 Do Q'#10;
      StartObject(ID+2); Write('<< /Length '+IntToStr(Length(Commands))+' >>'#10'stream'#10+Commands+'endstream'); EndObject;
      if Output.Size>512*1024*1024 then raise Exception.Create('PDF exceeds the 512 MiB memory limit; lower PDFResolution or split the job.');
    end;
    StartObject(1); Write('<< /Type /Catalog /Pages 2 0 R >>'); EndObject;
    StartObject(2); Write('<< /Type /Pages /Count '+IntToStr(Count)+' /Kids ['+Children+'] >>'); EndObject;
    XRef:=Output.Position; Write('xref'#10'0 '+IntToStr(Length(Offsets))+#10'0000000000 65535 f '#10);
    for I:=1 to High(Offsets) do Write(Format('%.10d 00000 n '#10,[Offsets[I]]));
    Write('trailer'#10'<< /Size '+IntToStr(Length(Offsets))+' /Root 1 0 R >>'#10+
      'startxref'#10+IntToStr(XRef)+#10'%%EOF'#10);
    Output.SaveToFile(FileName);
  finally Bitmap.Free; Compressed.Free; Output.Free; end;
end;

end.
