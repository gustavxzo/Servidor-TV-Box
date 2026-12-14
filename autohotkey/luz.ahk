#Requires AutoHotkey v2.0

; Atalhos de teclado para controlar a luz e a tomada pelo Home Assistant.
; O token NÃO fica aqui: crie um arquivo token.txt nesta mesma pasta
; com o seu token de acesso de longa duração do Home Assistant.

HA_URL  := "http://192.168.137.2:8123"
TOKEN   := Trim(FileRead(A_ScriptDir "\token.txt"), " `t`r`n")
LUZ     := "light.quarto_meu"
TOMADA  := "switch.tomada_meu_socket_1"

Chamar(dominio, servico, entidade, extra := "") {
    http := ComObject("WinHttp.WinHttpRequest.5.1")
    http.Open("POST", HA_URL "/api/services/" dominio "/" servico, false)
    http.SetRequestHeader("Authorization", "Bearer " TOKEN)
    http.SetRequestHeader("Content-Type", "application/json")
    corpo := '{"entity_id": "' entidade '"' (extra != "" ? ', ' extra : '') '}'
    http.Send(corpo)
}

Brilho(pct) {
    Chamar("light", "turn_on", LUZ, '"brightness_pct": ' pct)
}

; Ctrl + Alt + L -> alterna a lâmpada
^!l::Chamar("light", "toggle", LUZ)

; Ctrl + Alt + T -> alterna a tomada
^!t::Chamar("switch", "toggle", TOMADA)

; Ctrl + Alt + 1 / 2 -> liga / desliga a lâmpada
^!1::Chamar("light", "turn_on", LUZ)
^!2::Chamar("light", "turn_off", LUZ)

; Ctrl + Alt + 3 / 4 / 5 -> brilho 10% / 50% / 100%
^!3::Brilho(10)
^!4::Brilho(50)
^!5::Brilho(100)
