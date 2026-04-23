# Windows-AutoSetup-Script
 Un unico script PowerShell per configurare Windows 10/11: tweak, software Chocolatey, Office 2024 e Windows Update loop.

# Windows AutoSetup Script 🪟⚡

Uno script PowerShell "zero-touch" progettato per configurare Windows dopo un'installazione pulita. Gestisce tutto: dai tweak del registro all'installazione di software essenziale, fino al completamento totale di Windows Update con riavvii automatici.

## ✨ Caratteristiche principali
- 🛠️ **System Tweaks**: Menu classico Win11, estensioni file visibili, Dark Mode attiva.
- 🔒 **Security & Power**: UAC disabilitato, piano prestazioni elevate, timeout monitor eliminati.
- 🍫 **Software (Chocolatey)**: Chrome, Firefox, VLC, K-Lite, 7-Zip, Adobe Reader e altri.
- 📦 **Office 2024**: Download e installazione automatica dell'installer ufficiale Microsoft.
- 🔄 **Update Loop**: Ciclo continuo di aggiornamenti Windows con riavvio e ripresa automatica tramite Scheduled Task.

## 🚀 Come usarlo
1. Scarica il file `Setup.ps1`.
2. Fai clic destro sul file e seleziona **"Esegui con PowerShell"**.
3. Accetta la richiesta di privilegi di amministratore.
4. Lascia che lo script lavori. Il PC si riavvierà se necessario e lo script riprenderà da solo al login.

> **Nota:** Lo script pulirà automaticamente i task pianificati e le variabili temporanee una volta che non ci saranno più aggiornamenti disponibili.

## ⚠️ Requisiti
- Windows 10 o 11.
- Connessione internet attiva.
