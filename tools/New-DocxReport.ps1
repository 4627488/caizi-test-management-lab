param(
    [Parameter(Mandatory = $true)]
    [string]$TextFile,
    [Parameter(Mandatory = $true)]
    [string]$OutputFile,
    [string]$RepoUrl = ""
)

$ErrorActionPreference = "Stop"

function Escape-XmlText {
    param([string]$Text)
    return [System.Security.SecurityElement]::Escape($Text)
}

Add-Type -AssemblyName System.IO.Compression.FileSystem

$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("docxgen_" + [Guid]::NewGuid().ToString("N"))
$null = New-Item -ItemType Directory -Path $tempRoot
$null = New-Item -ItemType Directory -Path (Join-Path $tempRoot "_rels")
$null = New-Item -ItemType Directory -Path (Join-Path $tempRoot "word")

$text = Get-Content -LiteralPath $TextFile -Raw -Encoding UTF8
if ($RepoUrl) {
    $text += "`r`n`r`n八、实验仓库地址`r`n$RepoUrl`r`n"
}

$paragraphs = @()
foreach ($line in ($text -split "`r?`n")) {
    $escaped = Escape-XmlText $line
    if ([string]::IsNullOrWhiteSpace($line)) {
        $paragraphs += "<w:p/>"
    } else {
        $paragraphs += "<w:p><w:r><w:rPr><w:rFonts w:ascii='Calibri' w:hAnsi='Calibri' w:eastAsia='SimSun'/><w:sz w:val='24'/></w:rPr><w:t xml:space='preserve'>$escaped</w:t></w:r></w:p>"
    }
}

$contentTypes = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
</Types>
"@

$rels = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>
"@

$document = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:body>
    $($paragraphs -join "`r`n    ")
    <w:sectPr>
      <w:pgSz w:w="11906" w:h="16838"/>
      <w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440" w:header="720" w:footer="720" w:gutter="0"/>
    </w:sectPr>
  </w:body>
</w:document>
"@

Set-Content -LiteralPath (Join-Path $tempRoot "[Content_Types].xml") -Value $contentTypes -Encoding UTF8
Set-Content -LiteralPath (Join-Path $tempRoot "_rels/.rels") -Value $rels -Encoding UTF8
Set-Content -LiteralPath (Join-Path $tempRoot "word/document.xml") -Value $document -Encoding UTF8

if (Test-Path -LiteralPath $OutputFile) {
    Remove-Item -LiteralPath $OutputFile -Force
}

[System.IO.Compression.ZipFile]::CreateFromDirectory($tempRoot, $OutputFile)
Remove-Item -LiteralPath $tempRoot -Recurse -Force

