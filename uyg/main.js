const { app, BrowserWindow, ipcMain } = require('electron'), path = require('path'), H = 'http://10.0.2.2:8000/';
app.commandLine.appendSwitch('unsafely-treat-insecure-origin-as-secure', 'http://10.0.2.2:8000');
const yolla = (ad, v) => fetch(H + ad, { method: 'POST', body: String(v) }).catch(() => {});
process.on('uncaughtException', (e) => yolla('rotus-hata.txt', e.stack));
app.whenReady().then(async () => {
  try { require(path.join(__dirname, 'yapay-zeka.js')).kur((ad, f) => ipcMain.handle(ad, f)); } catch (e) { await yolla('rotus-hata.txt', e.stack); }
  for (const k of ['1', '2', '3']) {
    const p = new BrowserWindow({ width: 900, height: 700, webPreferences: { preload: path.join(__dirname, 'preload.js'), contextIsolation: true, sandbox: true } });
    p.webContents.on('render-process-gone', (_e, d) => yolla('rotus-coktu-' + k + '.txt', JSON.stringify(d)));
    const b = new Promise((ok) => { p.on('page-title-updated', (_e, t) => { if (t === 'bitti') ok(); }); p.webContents.on('render-process-gone', ok); setTimeout(ok, 420000); });
    p.loadURL(H + 'rotus.html?k=' + k).catch((e) => yolla('rotus-hata.txt', e.stack)); await b; p.destroy();
  }
  await yolla('rotus-tamam', 1); app.quit();
});
app.on('window-all-closed', () => {});
