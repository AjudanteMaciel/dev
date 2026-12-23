---
name: abrir-emulador
description: Abrir um emulador Android local (AVD) para testar aplicativos, em qualquer computador com o Android SDK. Usar quando o usuário pedir para abrir, iniciar ou reutilizar o emulador Android.
---

# Abrir emulador Android

Descobrir o SDK e os AVDs da máquina atual; não presumir caminho, sistema ou nome de dispositivo.

## 1. Localizar o SDK

Usar o primeiro diretório que existir e contiver `emulator/` e `platform-tools/`:

1. `ANDROID_HOME`, depois `ANDROID_SDK_ROOT`;
2. o padrão do sistema: `%LOCALAPPDATA%\Android\Sdk` (Windows), `~/Library/Android/sdk` (macOS) ou `~/Android/Sdk` (Linux);
3. a pasta acima de `platform-tools`, a partir do `adb` que estiver no `PATH`.

Se nenhum servir, informar o que falta e parar. Não instalar o SDK sem pedido. No Windows, os executáveis são `emulator.exe` e `adb.exe`.

## 2. Escolher o AVD

1. Listar os AVDs com `<sdk>/emulator/emulator -list-avds` e os dispositivos com `<sdk>/platform-tools/adb devices`.
2. Usar o AVD que o usuário indicar. Sem indicação, usar o que já estiver em execução; se nenhum estiver, o único existente. Havendo vários, perguntar qual.
3. Se não houver AVD, avisar e orientar a criação pelo Device Manager do Android Studio.

Para saber o AVD de um dispositivo em execução, usar `adb -s <serial> emu avd name`. Se o escolhido já estiver aberto, reutilizá-lo; nunca iniciar uma segunda instância do mesmo AVD.

## 3. Abrir

Iniciar em segundo plano, com janela visível, sem prender o terminal.

Windows (PowerShell):

```powershell
Start-Process -FilePath "<sdk>\emulator\emulator.exe" -ArgumentList '-avd','<avd>' -WindowStyle Normal
```

macOS e Linux:

```bash
nohup "<sdk>/emulator/emulator" -avd "<avd>" >/dev/null 2>&1 &
```

## 4. Conferir

Consultar `adb devices` e `adb -s <serial> shell getprop sys.boot_completed`. O valor `1` indica que o Android terminou de iniciar. Fazer verificações breves e manter o usuário informado se demorar. Distinguir janela aberta de inicialização concluída.

## Limites

Preservar os dados do AVD. Abrir o emulador não autoriza limpar dados, desinstalar aplicativos nem instalar APKs.
