# vm.py kur|dene : sanal bilgisayari acar, ekran goruntusu alir, sonuclari 'sonuc' klasorune toplar
import http.server, json, os, socket, subprocess, sys, threading, time
IS = sys.argv[1]; SURE = int(sys.argv[2]) * 60
os.makedirs('sonuc', exist_ok=True); bitti = threading.Event(); yavas = threading.Event(); tiklar = []
class S(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_POST(self):
        ad = os.path.basename(self.path); b = self.rfile.read(int(self.headers.get('Content-Length', 0)))
        open('sonuc/' + ad, 'wb').write(b); print(time.strftime('%T'), ad if not ad.startswith('gunluk') else 'gunluk', flush=True)
        if ad == 'bitti': bitti.set()
        if ad.startswith('tikla-'): tiklar.append([int(x) for x in ad.split('-')[1:3]])
        if ad == 'yavaslat': yavas.set()
        self.send_response(200); self.send_header('Content-Length', '0'); self.end_headers()
threading.Thread(target=http.server.ThreadingHTTPServer(('0.0.0.0', 8000), S).serve_forever, daemon=True).start()
# Pentium E5800: 2 cekirdek, SSE4.1 yok
a = ['qemu-system-x86_64', '-accel', 'kvm', '-machine', 'pc', '-cpu', 'Penryn,-sse4.1,enforce', '-smp', '2,sockets=1,cores=2,threads=1', '-m', '4096',
     '-drive', 'file=win.qcow2,if=ide,index=0,media=disk,cache=unsafe,discard=unmap,detect-zeroes=unmap,id=d0', '-nic', 'user,model=e1000', '-vga', 'std',
     '-usb', '-device', 'usb-tablet', '-rtc', 'base=localtime', '-display', 'none', '-qmp', 'unix:qmp.sock,server,nowait']
if IS == 'kur': a += ['-drive', 'file=win.iso,if=ide,index=2,media=cdrom', '-drive', 'file=cd.iso,if=ide,index=3,media=cdrom', '-boot', 'order=cd']
vm = subprocess.Popen(a); time.sleep(3)
q = socket.socket(socket.AF_UNIX); q.connect('qmp.sock'); f = q.makefile('rw')
def qmp(c, **k):
    f.write(json.dumps({'execute': c, 'arguments': k}) + '\n'); f.flush()
    while True:
        r = json.loads(f.readline())
        if 'return' in r or 'error' in r: return r
f.readline(); qmp('qmp_capabilities'); b = time.time(); n = 0
while vm.poll() is None and time.time() - b < SURE and not bitti.is_set():
    if yavas.is_set():
        yavas.clear(); hiz = os.environ.get('CPU_YUZDE', '0')
        if hiz != '0':
            os.makedirs('/sys/fs/cgroup/eskipc', exist_ok=True)
            open('/sys/fs/cgroup/eskipc/cpu.max', 'w').write(f'{int(hiz) * 1000} 100000'); open('/sys/fs/cgroup/eskipc/cgroup.procs', 'w').write(str(vm.pid))
        i = int(os.environ.get('DISK_IOPS', '0'))
        if i: print(qmp('block_set_io_throttle', device='d0', bps=90 << 20, bps_rd=0, bps_wr=0, iops=i, iops_rd=0, iops_wr=0))
    while tiklar:
        x, y = tiklar.pop(0); eks = lambda e, v, t: {'type': 'abs', 'data': {'axis': e, 'value': v * 32767 // t}}
        qmp('input-send-event', events=[eks('x', x, 1024), eks('y', y, 768)]); time.sleep(.3)
        for asagi in (True, False): qmp('input-send-event', events=[{'type': 'btn', 'data': {'button': 'left', 'down': asagi}}]); time.sleep(.15)
    try: qmp('screendump', filename=os.path.abspath(f'sonuc/ekran-{int(time.time() - b):05d}.png'), format='png')
    except Exception as e: print('ekran', e)
    time.sleep(60 if IS == 'kur' else 6)
ok = vm.poll() is not None if IS == 'kur' else bitti.is_set()
print(IS, 'tamam' if ok else 'SURE DOLDU', int(time.time() - b), 'sn', flush=True)
if vm.poll() is None: vm.kill()
sys.exit(0 if ok else 1)
