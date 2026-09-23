$ErrorActionPreference = 'Stop'
$docx = 'C:\Users\user\Documents\ChatGPT\IMMO_TG\Livrables\Memoire_Immo_Togo.docx'
$pdf = 'C:\Users\user\Documents\ChatGPT\IMMO_TG\tmp\memoire_immo_togo\final_render.pdf'
$word = New-Object -ComObject Word.Application
$word.Visible = $false
$word.DisplayAlerts = 0
try {
    $document = $word.Documents.Open($docx, $false, $false)
    foreach ($toc in $document.TablesOfContents) { $toc.Update() }
    $document.Fields.Update() | Out-Null
    $document.Repaginate()
    $document.Save()
    $document.ExportAsFixedFormat($pdf, 17)
    Write-Output $pdf
}
finally {
    if ($document) { $document.Close($false) }
    $word.Quit()
    [System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
}
