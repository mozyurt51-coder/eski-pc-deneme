const { contextBridge, ipcRenderer } = require('electron');
if (!location.search.includes('k=3')) contextBridge.exposeInMainWorld('fotomsMasaustu', { ai: {
  durum: () => ipcRenderer.invoke('ai-durum'), yukle: (ad, v) => ipcRenderer.invoke('ai-yukle', ad, v), calistir: (ad, g) => ipcRenderer.invoke('ai-calistir', ad, g) } });
