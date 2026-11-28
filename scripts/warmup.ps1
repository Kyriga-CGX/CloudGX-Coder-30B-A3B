$body = @{prompt = "Orchestrazione Mind: routing, barra, memoria. Sei operativo."; n_predict = 5; temperature = 0 } | ConvertTo-Json
$t = [DateTime]::Now
Invoke-RestMethod -Uri "http://127.0.0.1:8081/completion" -Method Post -Body $body -ContentType "application/json" -TimeoutSec 600 | Out-Null
echo ("warmup: " + [math]::Round(([DateTime]::Now - $t).TotalSeconds,1) + "s")
