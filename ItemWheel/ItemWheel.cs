using System.IO.Compression;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;
using System.Windows.Forms;
using System.Threading;
using System.Linq;
class Wheel : Form {
 [DllImport("kernel32.dll")] static extern IntPtr OpenProcess(int access,bool inherit,int id);
 [DllImport("kernel32.dll")] static extern bool ReadProcessMemory(IntPtr p,IntPtr a,byte[] b,int n,IntPtr got);
 [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr p);
 [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
 [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr w,out int pid);
 [DllImport("user32.dll")] static extern bool GetClientRect(IntPtr w,out Rectangle r);
 [DllImport("user32.dll")] static extern bool ClientToScreen(IntPtr w,ref Point p);
 [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
 [DllImport("user32.dll")] static extern IntPtr GetDC(IntPtr w);
 [DllImport("user32.dll")] static extern int ReleaseDC(IntPtr w,IntPtr d);
 [DllImport("gdi32.dll")] static extern IntPtr CreateCompatibleDC(IntPtr d);
 [DllImport("gdi32.dll")] static extern bool DeleteDC(IntPtr d);
 [DllImport("gdi32.dll")] static extern bool DeleteObject(IntPtr h);
 [DllImport("gdi32.dll")] static extern IntPtr SelectObject(IntPtr d,IntPtr o);
 [DllImport("user32.dll",SetLastError=true)] static extern bool UpdateLayeredWindow(IntPtr w, IntPtr d, ref Point xy,ref Size sz,IntPtr src,ref Point start,int key,ref int blend,int flags);
 protected override CreateParams CreateParams {get {var c=base.CreateParams;c.ExStyle|=0x80800A8;return c;}}
 protected override bool ShowWithoutActivation {get{return true;}}
 static string root=AppDomain.CurrentDomain.BaseDirectory;
 static string path;
 static Dictionary<int,string[]> items=new Dictionary<int,string[]>();
 static int[] bindings=new int[32], counts=new int[1534];
 static string[] pages={"ESSENTIALS","HUNTING","SUPPORT","FIELD"};
 static int page,sel,status,regular;
 static Color gold=Col("F3CD75"), white=Col("FFF7DB"), jade=Col("8BEAC1"), dark=Col("0E1B20");
 static Color Col(string s){return ColorTranslator.FromHtml("#"+s);}
 static string NameOf(int id){return items.ContainsKey(id)?items[id][1]:"Item "+id;}
 static PointF P(double a,double r){a*=Math.PI/180;return new PointF((float)(Math.Cos(a)*r),(float)(Math.Sin(a)*r));}
 static RectangleF Box(float x,float y,float r){return new RectangleF(x-r,y-r,2*r,2*r);}
 static void Disk(Graphics g,float x,float y,float r,Color fill,Color edge,float width){
  var box=Box(x,y,r);
  using(var b=new SolidBrush(fill))g.FillEllipse(b,box);
  if(width>0)using(var p=new Pen(edge,width))g.DrawEllipse(p,box);
 }
 static void Txt(Graphics g,string s,float x,float y,float size,Color ink,float max){
  using(var f=new Font("Segoe UI",size,FontStyle.Bold,GraphicsUnit.Pixel))
  using(var fmt=new StringFormat(){Alignment=StringAlignment.Center,LineAlignment=StringAlignment.Center,FormatFlags=StringFormatFlags.NoWrap})
  using(var b=new SolidBrush(ink)){
   var save=g.Save();g.TranslateTransform(x,y);
   float w=g.MeasureString(s,f).Width;if(w>max)g.ScaleTransform(max/w,1);
   g.DrawString(s,f,b,0,0,fmt);g.Restore(save);
  }
 }
 static void Shape(Graphics g,Color c,Color edge,params int[] v){
  Point[] pts=new Point[v.Length/2];for(int i=0;i<pts.Length;i++)pts[i]=new Point(v[i*2],v[i*2+1]);
  using(var b=new SolidBrush(c))g.FillPolygon(b,pts);
  using(var pen=new Pen(edge,2){LineJoin=LineJoin.Round})g.DrawPolygon(pen,pts);
 }
 static void Glyph(Graphics g,int id,bool have){
  string[] row;
  if(!items.TryGetValue(id,out row)){Txt(g,"?",0,0,30,white,40);return;}
  int k=int.Parse(row[2]), v=int.Parse(row[3]);
  if(ItemArt.Draw(g,k,v,have))return;
  string[] colors={"CDEDF6","FF826E","8FEB85","83BCFF","FFE173","C499F9","77E4DA","FF9D52","FF97CB","C49964","B9C2C3","E9E4CA","FFAACC"};
  Color c=have?Col(colors[v%colors.Length]):Col("56645F"),line=have?white:Col("88918B");
  Color hi=have?Color.White:Col("9DA8A4");
  string n=row[1];
  if(n.Contains("Whetstone")){
   Shape(g,c,line,-20,7,3,-16,18,-12,20,-4,-3,18,-19,14);
   Shape(g,Color.FromArgb(110,0,0,0),line,-20,7,-4,10,18,-12,20,-4,-3,18,-19,14);
  }else if(n.Contains("Herb")||n.Contains("berry")||n.Contains("Seed")){
   Shape(g,c,line,-12,11,-15,1,-11,-10,1,-14,16,-17,14,0,8,9,-3,13);
   using(var p=new Pen(line,2.6f)){g.DrawLine(p,-17,18,9,-9);g.DrawLine(p,-3,5,-3,-6);g.DrawLine(p,-3,5,7,5);}
   if(!n.Contains("Herb")){Disk(g,9,8,7,c,line,2);Disk(g,0,13,6,c,line,2);}
  }else if(n.Contains("Trap")){
   Shape(g,c,line,-19,-12,-3,-6,15,-18,9,-1,19,14,1,8,-15,18,-8,2);
   Disk(g,0,0,9,dark,line,2);Disk(g,0,0,4,c,line,1);
  }else if(k==2 || n.Contains("Bomb") || n.Contains("ball")){
   Shape(g,c,line,-6,-11,-3,-17,7,-15,6,-9);Disk(g,-1,3,15,c,line,2);
   Disk(g,-6,-2,4,hi,line,0);Disk(g,11,-17,3,gold,line,1);
  }else if(k==4||n.Contains("Ration")){
   using(var p=new Pen(line,6)){g.DrawLine(p,-14,13,14,-13);}
   Disk(g,-14,13,4,line,line,0);Disk(g,14,-13,4,line,line,0);
   Shape(g,c,line,-15,-4,-5,-13,6,-14,15,-5,14,5,5,14,-5,13,-14,6);
   Disk(g,-5,4,7,Color.FromArgb(100,0,0,0),line,2);
  }else if(n.Contains("Pickaxe")||n.Contains("Net")){
   using(var p=new Pen(line,5))g.DrawLine(p,-13,16,11,-12);
   if(n.Contains("Net")) Disk(g,6,-6,13,c,line,3);
   else Shape(g,c,line,-11,-19,2,-18,15,-9,19,5,10,-4,-2,-13);
  }else if(k==25){
   Shape(g,Color.FromArgb(170,36,68,70),line,-6,-15,6,-15,6,-6,15,1,15,11,8,18,-8,18,-15,11,-15,1,-6,-6);
   Shape(g,c,c,-11,4,-4,5,5,2,11,2,11,10,6,14,-6,14,-11,10);
   Shape(g,have?gold:c,line,-8,-18,8,-18,8,-13,-8,-13);
   Disk(g,-6,7,3,hi,line,0);
   if(n.Contains("Mega")){using(var p=new Pen(hi,3)){g.DrawLine(p,9,-4,19,-4);g.DrawLine(p,14,-9,14,1);}}
  }else{
   Shape(g,c,line,0,-18,13,-13,18,0,13,13,0,18,-13,13,-18,0,-13,-13);
   Txt(g,n.Substring(0,1),0,0,21,dark,24);
  }
 }
 static Bitmap Render(int size){
  Bitmap bit=new Bitmap(size,size,PixelFormat.Format32bppPArgb);
  using(Graphics g=Graphics.FromImage(bit)){
   g.SmoothingMode=SmoothingMode.AntiAlias;g.TextRenderingHint=System.Drawing.Text.TextRenderingHint.AntiAliasGridFit;
   g.TranslateTransform(size/2f,size/2f);g.ScaleTransform(size/520f,size/520f);
   Disk(g,0,4,206,Color.FromArgb(96,0,0,0),dark,0);
   Disk(g,0,0,203,Color.FromArgb(165,7,15,17),Col("736C4D"),2);
   Disk(g,0,0,198,Color.Transparent,gold,1);
   for(int i=0;i<8;i++){
    bool hot=i+1==sel;int id=bindings[page*8+i];int num=counts[id];bool have=num>0;
    float ang=i*45-90;
    using(var gp=new GraphicsPath()){
     gp.AddArc(Box(0,0,195),ang-21.7f,43.4f);
     gp.AddArc(Box(0,0,95),ang+21.7f,-43.4f);gp.CloseFigure();
     using(var b=new LinearGradientBrush(new RectangleF(-195,-195,390,390),hot?Col("3F7859"):Color.FromArgb(190,13,30,32),hot?Col("236452"):Color.FromArgb(150,41,57,58),ang))g.FillPath(b,gp);
     using(var pen=new Pen(hot?gold:Col("53605A"),hot?3:1))g.DrawPath(pen,gp);
    }
    var pos=P(ang,146);var save=g.Save();g.TranslateTransform(pos.X,pos.Y);
    Disk(g,0,0,33,hot?Col("172C2C"):Color.FromArgb(110,6,13,16),hot?gold:Col("61706B"),hot?3:1);
    Glyph(g,id,have);
    Disk(g,23,22,14,dark,have?(hot?gold:Col("A2B7A6")):Col("815544"),1.6f);
    Txt(g,num.ToString(),23,21.5f,18,have?white:Col("F69B80"),26);
    g.Restore(save);var pt=P(ang,203);
    save=g.Save();g.TranslateTransform(pt.X,pt.Y);g.RotateTransform(ang);
    Shape(g,hot?gold:dark,hot?white:gold,-5,0,0,-4,hot?12:5,0,0,4);
    g.Restore(save);
   }
   Disk(g,0,0,90,Col("112124"),Col("9A9166"),2);
   Disk(g,0,0,85,Color.Transparent,Col("384F4D"),1);
   for(int i=0;i<4;i++){
    using(var pen=new Pen(i==page?gold:Col("506665"),i==page?5:2))g.DrawArc(pen,Box(0,0,90),i*90-129,78);
   }
   string label=sel==0?"Right stick":NameOf(bindings[page*8+sel-1]);
   string hint=sel==0?"Aim to choose":(counts[bindings[page*8+sel-1]]>0?"Center to use":"Not in pouch");
   if(sel==0 && status>0 && status<=4){label=new[]{"","Requested","Empty","Assigned","Unavailable"}[status];hint=status==3?NameOf(regular):"Aim to choose";}
   Txt(g,"0"+(page+1)+"  /  "+pages[page],0,-44,13,gold,134);
   Txt(g,label,0,-9,24,white,161);
   Txt(g,hint,0,20,15,hint=="Not in pouch"?Col("FFA28D"):jade,144);
   for(int i=0;i<4;i++){var pt=P(i*90-90,10);Disk(g,pt.X,pt.Y+52,3.4f,i==page?gold:Col("70817C"),gold,0);}
   using(var b=new SolidBrush(Color.FromArgb(227,12,25,28)))g.FillRectangle(b,-205,218,410,33);
   Txt(g,"D-pad  Page    /    RS click  Assign    /    LB up  Cancel",0,234,17,white,397);
  }return bit;
 }

 Process game;
 IntPtr handle;
 long mem,addr;
 int saved,prevHash;
 System.Windows.Forms.Timer timer=new System.Windows.Forms.Timer();
 static int N(byte[] a,int o){return a[o]<<24|a[o+1]<<16|a[o+2]<<8|a[o+3];}
 static int H(byte[] a,int o){return a[o]*256+a[o+1];}
 bool Read(long a,byte[] buf){return ReadProcessMemory(handle,new IntPtr(mem+a),buf,buf.Length,IntPtr.Zero);}
 void Draw(Point pt,int size){
  using(Bitmap img=Render(size)){
   var screen=GetDC(IntPtr.Zero);var dc=CreateCompatibleDC(screen);
   var bmp=img.GetHbitmap(Color.FromArgb(0));var old=SelectObject(dc,bmp);
   try{
    Point zero=new Point();Size sz=img.Size;int blend=0x01ff0000;
    bool shown=UpdateLayeredWindow(Handle,screen,ref pt,ref sz,dc,ref zero,0,ref blend,2);
    int err=Marshal.GetLastWin32Error();
    if(DateTime.UtcNow<demo)File.WriteAllText(Path.Combine(root,"demo.txt"),"Window "+Handle+" draw "+shown+" err "+err+" image "+bmp+" pt "+pt+" size "+size);
   }finally{SelectObject(dc,old);DeleteObject(bmp);DeleteDC(dc);ReleaseDC(IntPtr.Zero,screen);}
  }
 }
 static string asm;
 static void Persist(){
  var text=File.ReadAllText(asm);var table=string.Join("\n",bindings.Select(x=>".uint "+x));
  var edit=new Regex(@"(?m)^; WHEEL BEGIN\r?\n(?:\.uint [0-9]+\r?\n){32}; WHEEL END");
  if(edit.Matches(text).Count!=1)throw new IOException("Shortcut table has changed");
  File.WriteAllText(asm+".new",edit.Replace(text,"; WHEEL BEGIN\n"+table+"\n; WHEEL END"),new UTF8Encoding(false));
  File.Replace(asm+".new",asm,null);
 }
 bool displayed;
 [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr w);
 [DllImport("user32.dll")] static extern bool IsIconic(IntPtr w);
 [DllImport("user32.dll")] static extern bool EnumWindows(Visitor fn,IntPtr arg);
 delegate bool Visitor(IntPtr w,IntPtr arg);
 IntPtr FindViewport(){
  IntPtr candidate=IntPtr.Zero;
  int best=0;
  EnumWindows(delegate(IntPtr w,IntPtr arg){
   int p;GetWindowThreadProcessId(w,out p);Rectangle rect;
   if(p==game.Id && IsWindowVisible(w) && !IsIconic(w) && GetClientRect(w,out rect) && rect.Width*rect.Height>best){
    best=rect.Width*rect.Height;candidate=w;
   }
   return true;
  },IntPtr.Zero);
  return candidate;
 }
 void HideWheel(){if(displayed){ShowWindow(Handle,0);displayed=false;}prevHash=0;}
 DateTime lastMotion=DateTime.UtcNow;
 int lastClock;
 static DateTime demo=DateTime.MinValue;
 [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr w, int mode);
 [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr w,IntPtr after,int x,int y,int width,int height,uint flags);

 [DllImport("user32.dll",EntryPoint="SetWindowLongPtrW",SetLastError=true)] static extern IntPtr OwnerWindow(IntPtr h,int n,IntPtr val);
 IntPtr ownerWindow;
 DateTime lastHeld=DateTime.MinValue;
 bool Held(byte[] a){
  if(N(a,20)==1 && N(a,8)>0 && N(a,12)>0){lastHeld=DateTime.UtcNow;return true;}
  return displayed && (DateTime.UtcNow-lastHeld).TotalMilliseconds<62;
 }
 static Rectangle WheelBounds(int clientWidth,int clientHeight){
  // Work in the centered 16:9 game viewport, ignoring black bars.
  int vw=Math.Min(clientWidth,clientHeight*16/9);
  int vh=Math.Min(clientHeight,clientWidth*9/16);
  int size=vh*42/100;
  int x=(clientWidth-vw)/2+vw*879/1000-size/2;
  int y=(clientHeight-vh)/2+vh*82/100-size;
  return new Rectangle(x,y,size,size);
 }
 void Poll(object sender,EventArgs e){
  if(game.HasExited){Application.ExitThread();return;}
  byte[] a=new byte[192];
  if(!Read(addr,a)||N(a,0)!=0x52574c31||N(a,4)!=0x4d483355){HideWheel();return;}
  int clock=N(a,52);
  if(clock!=lastClock){lastMotion=DateTime.UtcNow;lastClock=clock;}
  for(int i=0;i<32;i++){int id=N(a,64+i*4);if(id<2||id>=1533){HideWheel();return;}bindings[i]=id;}
  if(N(a,40)!=saved){
   try{Persist();saved=N(a,40);}
   catch(IOException){saved=N(a,40);File.WriteAllText(Path.Combine(root,"wheel-warning.txt"),"Shortcut updated for this session only. Check pack write permissions.");}
   catch(UnauthorizedAccessException){saved=N(a,40);}
  }
  IntPtr fg=ownerWindow;
  if(DateTime.UtcNow<demo && N(a,8)>0){a[23]=1;}
  if(!Held(a) || (DateTime.UtcNow-lastMotion).TotalSeconds>0.5){HideWheel();return;}
  if(!displayed || fg==IntPtr.Zero || !IsWindowVisible(fg) || IsIconic(fg))fg=FindViewport();
  if(fg==IntPtr.Zero){HideWheel();return;}
  int s=N(a,16);page=N(a,28);sel=N(a,24);status=N(a,44);
  byte[] pouch=new byte[146];
  if(s<0x10000000||s>=0x50000000 || page<0||page>3||sel<0||sel>8||!Read(s+0x4d8,pouch)){HideWheel();return;}
  int ix=H(pouch,144);regular=ix<24?H(pouch,ix*4):0;
  Array.Clear(counts,0,counts.Length);
  for(int i=0;i<96;i+=4){int id=H(pouch,i);if(id<counts.Length)counts[id]+=H(pouch,i+2);}
  Rectangle rc;
  if(!GetClientRect(fg,out rc)||rc.Width<350||rc.Height<300){HideWheel();return;}
  Rectangle placement=WheelBounds(rc.Width,rc.Height);
  int size=placement.Width;
  Point pt=placement.Location;ClientToScreen(fg,ref pt);
  int hash=sel+page*16+status*256+regular*8192;
  for(int i=page*8;i<page*8+8;i++) hash=unchecked(hash*31+bindings[i]*100+counts[bindings[i]]);
  hash=unchecked(hash*31+size+pt.X*37+pt.Y*257);
  if(hash!=prevHash||!displayed){if(ownerWindow!=fg){OwnerWindow(Handle,-8,fg);ownerWindow=fg;}
   Draw(pt,size);
   if(!displayed){SetWindowPos(Handle,new IntPtr(-1),pt.X,pt.Y,size,size,0x50);displayed=true;}
   prevHash=hash;}
 }
 Wheel(Process p,long b,long a){
  game=p;mem=b;addr=a;handle=OpenProcess(0x10,false,p.Id);
  if(handle==IntPtr.Zero)throw new IOException("Cannot read the selected Cemu instance.");
  FormBorderStyle=FormBorderStyle.None;StartPosition=FormStartPosition.Manual;TopMost=true;ShowInTaskbar=false;
  timer.Interval=16;timer.Tick+=Poll;timer.Start();
 }
 protected override void Dispose(bool disposing){if(disposing){timer.Dispose();if(handle!=IntPtr.Zero){CloseHandle(handle);handle=IntPtr.Zero;}}base.Dispose(disposing);}
 static string ReadLog(){
  using(var fs=new FileStream(Path.Combine(path,"log.txt"),FileMode.Open,FileAccess.Read,FileShare.ReadWrite|FileShare.Delete))
  using(var sr=new StreamReader(fs))return sr.ReadToEnd();
 }
 [STAThread] static void Main(string[] args){
  SetProcessDPIAware();
  try{
   foreach(string row in File.ReadAllLines(Path.Combine(root,"Items.txt"))){if(row.Length>0){var r=row.Split('|');items[int.Parse(r[0])]=r;}}
   if(args.Length>0&&args[0]=="--preview"){
    ItemArt.Load(args.Length>1?args[1]:Path.GetFullPath(Path.Combine(root,"..","portable")),items.Values);
    bindings=new int[]{10,9,23,24,167,208,176,1011}.Concat(Enumerable.Repeat(9,24)).ToArray();
    counts[10]=9;counts[9]=10;counts[23]=5;counts[24]=5;counts[167]=20;counts[208]=2;counts[176]=7;sel=3;
    using(var img=Render(520))img.Save(Path.Combine(root,"Wheel-preview.png"));return;
   }
   if(args.Length>1 && args[1]=="--demo")demo=DateTime.UtcNow.AddSeconds(6);
   path=Path.GetFullPath(args.Length>0?args[0]:Path.Combine(root,"..","portable"));
   ItemArt.Load(path,items.Values);
   asm=Path.Combine(path,"graphicPacks","MH3U_ItemWheel","patch_wheel.asm");
   if(!File.Exists(asm)) throw new IOException("Pass the Cemu data folder containing the Radial Item Wheel pack.");
   string dir=Directory.GetParent(path.TrimEnd('\\','/')).FullName;
   Process game=null;Match baseM=null,packM=null;
   for(int i=0;i<180;i++){
    game=Process.GetProcessesByName("Cemu_release").FirstOrDefault(p=>string.Equals(Path.GetDirectoryName(p.MainModule.FileName),dir,StringComparison.OrdinalIgnoreCase));
    if(game!=null && File.Exists(Path.Combine(path,"log.txt"))){
     string log=ReadLog();
     baseM=Regex.Match(log,@"Init Wii U memory space \(base: 0x([0-9a-fA-F]+)");
     packM=Regex.Match(log,@"Applying patch group 'MH3U_RadialWheel_US_v32' \(Codecave: ([0-9a-fA-F]+)-");
     if(baseM.Success&&packM.Success&&log.Contains("00050000-10118300")){
      var h=OpenProcess(0x10,false,game.Id);
      byte[] marker=new byte[8];
      bool correct=false;
      if(h!=IntPtr.Zero){
       try{ correct=ReadProcessMemory(h,new IntPtr(Convert.ToInt64(baseM.Groups[1].Value,16)+Convert.ToInt64(packM.Groups[1].Value,16)),marker,8,IntPtr.Zero) && N(marker,0)==0x52574c31 && N(marker,4)==0x4d483355; }
       finally{CloseHandle(h);}
      }
      if(correct)break;
      packM=null;
     }
    }
    Thread.Sleep(250);
   }
   if(game==null||baseM==null||!baseM.Success||!packM.Success)throw new IOException("Start MH3U USA v32 in the matching portable Cemu with Radial Item Wheel enabled.");
   bool first;
   using(var single=new Mutex(true,"Local\\MH3U_ItemWheel_"+game.Id,out first)){
    if(!first)return;
    using(var window=new Wheel(game,Convert.ToInt64(baseM.Groups[1].Value,16),Convert.ToInt64(packM.Groups[1].Value,16)))Application.Run();
   }
  }catch(Exception e){MessageBox.Show(e.Message,"MH3U Item Wheel");}
 }
}

internal static class ItemArt {
 static int Big(byte[] b,int p){return b[p]<<24|b[p+1]<<16|b[p+2]<<8|b[p+3];}
 static byte[] LoadTex(string path,string key) {
  using(var fs=File.OpenRead(path))
  using(var rd=new BinaryReader(fs)){
   byte[] head=rd.ReadBytes(12);
   if(head.Length<12||Big(head,0)!=0x00435241)throw new InvalidDataException("ARC header");
   int count=head[6]*256+head[7];
   if(count>4096)throw new InvalidDataException("ARC count");
   for(int i=0;i<count;i++){
    byte[] h=rd.ReadBytes(80);
    if(h.Length!=80)throw new InvalidDataException("ARC table");
    if(Encoding.ASCII.GetString(h,0,64).TrimEnd('\0')!=key)continue;
    int size=Big(h,68),raw=Big(h,72)>>3,offset=Big(h,76);
    if(offset<12+80*count||size<6||size>5000000||offset>fs.Length-size||raw<32||raw>4194320)throw new InvalidDataException("ARC texture length");
    fs.Position=offset+2;
    byte[] data=new byte[raw];
    using(var z=new DeflateStream(new MemoryStream(rd.ReadBytes(size-6)),CompressionMode.Decompress)){
     for(int pos=0;pos<raw;){
      int n=z.Read(data,pos,raw-pos);if(n==0)throw new InvalidDataException("Truncated texture");pos+=n;
     }
    }
    if(Big(data,0)!=0x00584554||Big(data,12)!=0x010c0008)throw new InvalidDataException("Texture format");
    return data;
   }
   throw new InvalidDataException("Missing texture");
  }
 }
 static int C565(int value){
  int r=value>>11,g=(value>>5)&63,b=value&31;
  return ((r*255/31)<<16)|((g*255/63)<<8)|(b*255/31);
 }
 static int Mix(int a,int b){return (((2*(a>>16)+(b>>16))/3)<<16)|(((2*((a>>8)&255)+((b>>8)&255))/3)<<8)|((2*(a&255)+(b&255))/3);}
 static int Pos(int x,int y,int width){
  // Wii U GX2 block order for this 128-bit BC2 texture.
  int micro=(y&1)|((x&7)<<1)|((y&6)<<3);

  int pipe=((y>>3)^(x>>3))&1;
  int bank=(((y>>5)^(x>>3))&1)|((((y>>4)^(x>>4))&1)<<1);
  int tile=((y>>4)*(width>>5)+(x>>5))*64+micro;
  return (tile&15)|((tile&~15)<<3)|(pipe<<4)|(bank<<5);
 }
 static Bitmap Decode(string path){
  byte[] d=LoadTex(path,@"GUI\Texture\common\td_icon_ID_eng");
  int w=Big(d,8)&8191,h=(Big(d,8)>>13)&8191;
  if(w!=1024||h!=1024||w*h!=d.Length-16)throw new InvalidDataException("Texture dimensions");
  int[] pixels=new int[w*h],col=new int[4];
  for(int y=0;y<h/4;y++)for(int x=0;x<w/4;x++){
   int off=16+16*Pos(x,y,w/4);
   col[0]=C565(d[off+8]+256*d[off+9]);col[1]=C565(d[off+10]+256*d[off+11]);
   col[2]=Mix(col[0],col[1]);col[3]=Mix(col[1],col[0]);
   for(int j=0;j<4;j++)for(int i=0;i<4;i++){
    int alpha=((d[off+2*j+i/2]>>(4*(i&1)))&15)*17;
    pixels[(y*4+j)*w+x*4+i]=(alpha<<24)|col[(d[off+12+j]>>(2*i))&3];
   }
  }
  var bm=new Bitmap(w,h,PixelFormat.Format32bppArgb);
  var bits=bm.LockBits(new Rectangle(0,0,w,h),ImageLockMode.WriteOnly,PixelFormat.Format32bppArgb);
  Marshal.Copy(pixels,0,bits.Scan0,pixels.Length);bm.UnlockBits(bits);
  return bm;
 }

 // Textures use white for full color and black for the outline.
 // The same texture and tint are shared by multiple item IDs.
 static readonly int[] Palette={0xf5f5f5,0xe1505c,0x69bf83,0x9fbbff,0xf7cf65,0xc3a3d1,0x9bdff0,0xf79a65,0xf8889d,0xadd56d,0xaaaaaa,0xc1972e,0x57ebc7,0x55893b};
 static readonly Dictionary<int,Bitmap> icons=new Dictionary<int,Bitmap>();
 internal static int Load(string portable,IEnumerable<string[]> rows){
  foreach(Bitmap b in icons.Values)b.Dispose();
  icons.Clear();
  try{
   string path=Path.Combine(portable,@"mlc01\usr\title\0005000e\10118300\content\nativeCafe\arc\ID\ID_com_eng.arc");
   if(!File.Exists(path))return 0;
   using(var sheet=Decode(path)){
    foreach(string[] row in rows){
     int k=int.Parse(row[2]),v=int.Parse(row[3]);
     if(k<1||k>49||v<0||v>=Palette.Length)continue;
     int key=k*32+v*2;
     if(icons.ContainsKey(key))continue;
     int ox=(k%10)*50,oy=k/10*50;
     Color tint=Color.FromArgb(Palette[v]|unchecked((int)0xff000000));
     var normal=new Bitmap(50,50,PixelFormat.Format32bppPArgb);
     var empty=new Bitmap(50,50,PixelFormat.Format32bppPArgb);
     int area=0;
     for(int y=0;y<50;y++)for(int x=0;x<50;x++){
      Color p=sheet.GetPixel(x+ox,y+oy);
      if(p.A==0)continue;
      area++;
      int r=(p.R*tint.R+127)/255,g=(p.G*tint.G+127)/255,b=(p.B*tint.B+127)/255;
      normal.SetPixel(x,y,Color.FromArgb(p.A,r,g,b));
      empty.SetPixel(x,y,Color.FromArgb(p.A*3/4,r*3/4,g*3/4,b*3/4));
     }
     if(area<20){normal.Dispose();empty.Dispose();continue;}
     icons.Add(key,normal);icons.Add(key+1,empty);
    }
   }
  }catch(InvalidDataException){}catch(IOException){}catch(UnauthorizedAccessException){}
  return icons.Count/2;
 }
 internal static bool Draw(Graphics g,int kind,int variant,bool have){
  Bitmap sprite;
  if(!icons.TryGetValue(kind*32+variant*2+(have?0:1),out sprite))return false;
  var state=g.Save();
  g.InterpolationMode=InterpolationMode.HighQualityBicubic;
  g.PixelOffsetMode=PixelOffsetMode.Half;
  g.DrawImage(sprite,new Rectangle(-25,-25,48,48),0,0,50,50,GraphicsUnit.Pixel);
  g.Restore(state);
  return true;
 }
}
