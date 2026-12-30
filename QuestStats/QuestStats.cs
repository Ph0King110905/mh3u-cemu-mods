using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text.RegularExpressions;
using System.Windows.Forms;

sealed class MonsterRow {
    public uint Entity, Species, Hp, LastHp;
    public bool Target;
    public readonly long[] Damage=new long[5], Highest=new long[5], Hits=new long[5], Status=new long[5];
    public long Total { get { return Damage.Sum(); } }
    public string Label { get { return (Target?"Target • ":"")+"Monster "+Species+" ("+Hp.ToString("N0")+" HP, ID "+Entity+")"; } }
}
sealed class QuestSnapshot {
    public uint Epoch, Phase, StartTimeFrames, LocalSlot, Overflow;
    public List<MonsterRow> Monsters=new List<MonsterRow>();
    static uint U(byte[] b,int i) {return (uint)(b[i]<<24|b[i+1]<<16|b[i+2]<<8|b[i+3]);}
    public static QuestSnapshot Parse(byte[] b) {
        if(b==null||b.Length!=64+64*112||U(b,0)!=0x51535453||U(b,4)!=0x4D483355||U(b,8)!=2||(U(b,12)&1)!=0)return null;
        var s=new QuestSnapshot {Epoch=U(b,16),Phase=U(b,20),StartTimeFrames=U(b,24),LocalSlot=U(b,32),Overflow=U(b,52)};
        for(int i=0;i<64;i++){
            int at=64+i*112;
            if(U(b,at)==0)continue;
            var m=new MonsterRow{Entity=U(b,at+8),Species=U(b,at+12),Hp=U(b,at+16),LastHp=U(b,at+20)};
            m.Target=((U(b,36)&0x68)==8&&m.Species==U(b,40))||((U(b,44)&0x68)==8&&m.Species==U(b,48));
            for(int p=0;p<5;p++){m.Damage[p]=U(b,at+24+4*p);m.Highest[p]=U(b,at+44+4*p);m.Hits[p]=U(b,at+64+4*p);m.Status[p]=U(b,at+84+4*p);}
            if(m.Total>0&&m.Hp>0)s.Monsters.Add(m);
        }
        return s;
    }
    public MonsterRow Combine(IEnumerable<MonsterRow> rows) {
        var total=new MonsterRow();
        foreach(var row in rows){total.Hp+=row.Hp;for(int i=0;i<5;i++){total.Damage[i]+=row.Damage[i];total.Highest[i]=Math.Max(total.Highest[i],row.Highest[i]);total.Hits[i]+=row.Hits[i];total.Status[i]+=row.Status[i];}}
        return total;
    }
}
sealed class DamageChart : Control {
    public MonsterRow Row;
    public uint LocalSlot;
    static readonly Color[] Colors={Color.FromArgb(78,156,217),Color.FromArgb(91,198,153),Color.FromArgb(233,167,74),Color.FromArgb(190,148,234),Color.FromArgb(136,148,163)};
    public static string Player(int p,uint slot){return p==4?"Other / unknown":"Player "+(p+1)+(p==slot?" (you)":"");}
    public DamageChart(){DoubleBuffered=true;BackColor=Color.FromArgb(34,43,54);ForeColor=Color.White;}
    protected override void OnPaint(PaintEventArgs e){
        base.OnPaint(e);
        var g=e.Graphics;g.Clear(BackColor);
        using(var font=new Font("Segoe UI",10,FontStyle.Regular))
        using(var bold=new Font("Segoe UI",10,FontStyle.Bold))
        using(var muted=new SolidBrush(Color.FromArgb(173,186,200)))
        using(var white=new SolidBrush(Color.White)){
            if(Row==null){g.DrawString("No recorded damage yet.",font,muted,18,22);return;}
            float w=Width;float track=Math.Max(80,w-470);
            g.DrawString("Hunter",bold,muted,18,15);g.DrawString("Damage / share",bold,muted,175,15);
            g.DrawString("Biggest hit",bold,muted,w-260,15);g.DrawString("% max HP",bold,muted,w-134,15);
            for(int p=0;p<5;p++){
                float y=49+p*57;
                if(Row.Hits[p]==0&&p==4)continue;
                double share=Row.Total==0?0:Row.Damage[p]*100.0/Row.Total;
                g.DrawString(Player(p,LocalSlot),font,white,18,y+3);g.DrawString("Status: "+Row.Status[p].ToString("N0"),font,muted,18,y+26);
                using(var rail=new SolidBrush(Color.FromArgb(63,74,86)))g.FillRectangle(rail,175,y+28,track,7);
                using(var brush=new SolidBrush(Colors[p]))g.FillRectangle(brush,175,y+28,(float)(track*share/100),7);
                g.DrawString(Row.Damage[p].ToString("N0")+"  •  "+share.ToString("0.0")+"%",bold,white,175,y);
                g.DrawString(Row.Highest[p].ToString("N0"),bold,white,w-260,y+3);
                g.DrawString((Row.Hp==0?0:Row.Damage[p]*100.0/Row.Hp).ToString("0.0")+"%",font,white,w-134,y+3);
            }
        }
    }
}
sealed class QuestWindow : Form {
    const int SizeBytes=64+64*112;
    [DllImport("kernel32.dll")]static extern IntPtr OpenProcess(int access,bool inherit,int id);
    [DllImport("kernel32.dll")]static extern bool ReadProcessMemory(IntPtr h,IntPtr address,byte[] data,IntPtr length,out IntPtr read);
    [DllImport("kernel32.dll")]static extern bool CloseHandle(IntPtr h);
    [DllImport("user32.dll")]static extern bool SetProcessDPIAware();
    static uint U(byte[] b,int i){return (uint)(b[i]<<24|b[i+1]<<16|b[i+2]<<8|b[i+3]);}
    readonly string expectedExe;
    readonly Timer timer=new Timer();
    readonly NotifyIcon tray=new NotifyIcon();
    readonly Label title=new Label(),subtitle=new Label(),summary=new Label(),note=new Label();
    readonly ComboBox targets=new ComboBox();
    readonly DamageChart chart=new DamageChart();
    readonly Button export=new Button();
    Process game;IntPtr handle;long address;uint displayedEpoch;
    QuestSnapshot recent;
    bool updating;
    DateTime nextAttach;
    public QuestWindow(string exe){
        expectedExe=exe;
        Text="MH3U | Quest Damage Summary";ClientSize=new Size(880,510);MinimumSize=new Size(760,540);StartPosition=FormStartPosition.CenterScreen;
        BackColor=Color.FromArgb(22,29,37);ForeColor=Color.White;Font=new Font("Segoe UI",10);
        title.Text="Quest damage summary";title.Font=new Font("Segoe UI",23,FontStyle.Bold);title.SetBounds(22,18,835,45);
        subtitle.Text="Waiting for a MH3U USA v32 quest";subtitle.ForeColor=Color.LightSlateGray;subtitle.SetBounds(24,66,820,24);
        targets.DropDownStyle=ComboBoxStyle.DropDownList;targets.SetBounds(24,105,620,32);targets.SelectedIndexChanged+=delegate{if(!updating)Render();};
        export.Text="Save CSV";export.SetBounds(718,103,136,32);export.Enabled=false;export.Click+=delegate{Export();};
        summary.Font=new Font("Segoe UI",12,FontStyle.Bold);summary.SetBounds(24,146,830,34);
        chart.SetBounds(24,183,830,335);chart.Anchor=AnchorStyles.Top|AnchorStyles.Left|AnchorStyles.Right;
        note.Text="Damage records include overkill. Percentage of max HP and recorded damage share are separate; status ownership uses the latest recorded buildup; uncaptured network damage may be absent.";note.ForeColor=Color.LightSlateGray;note.SetBounds(24,535,830,45);note.Anchor=AnchorStyles.Bottom|AnchorStyles.Left|AnchorStyles.Right;
        ClientSize=new Size(880,590);
        Controls.AddRange(new Control[]{title,subtitle,targets,export,summary,chart,note});
        tray.Icon=SystemIcons.Application;tray.Text="MH3U Quest Stats";tray.Visible=true;tray.DoubleClick+=delegate{Show();Activate();};
        var menu=new ContextMenuStrip();menu.Items.Add("Show summary",null,delegate{Show();Activate();});menu.Items.Add("Exit",null,delegate{tray.Visible=false;Application.Exit();});tray.ContextMenuStrip=menu;
        FormClosing+=delegate(object sender,FormClosingEventArgs e){if(e.CloseReason==CloseReason.UserClosing){e.Cancel=true;Hide();}};
        timer.Interval=500;timer.Tick+=delegate{Tick();};timer.Start();
    }
    protected override bool ShowWithoutActivation {get{return true;}}
    byte[] Read(long at,int n){
        byte[] b=new byte[n];IntPtr got;
        return ReadProcessMemory(handle,new IntPtr(at),b,new IntPtr(n),out got)&&got.ToInt64()==n?b:null;
    }
    void Detach(){if(handle!=IntPtr.Zero){CloseHandle(handle);handle=IntPtr.Zero;}if(game!=null){game.Dispose();game=null;}}
    bool Attach(){
        foreach(var p in Process.GetProcesses()){
            if(!p.ProcessName.StartsWith("Cemu",StringComparison.OrdinalIgnoreCase)){p.Dispose();continue;}
            try{
                string exe=p.MainModule.FileName;if(expectedExe!=null&&!String.Equals(Path.GetFullPath(expectedExe),exe,StringComparison.OrdinalIgnoreCase)){p.Dispose();continue;}
                string dir=Path.GetDirectoryName(exe);
                foreach(string folder in new[]{Path.Combine(dir,"portable"),dir,Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData),"Cemu")}){
                    string file=Path.Combine(folder,"log.txt");if(!File.Exists(file))continue;string log;
                    using(var fs=new FileStream(file,FileMode.Open,FileAccess.Read,FileShare.ReadWrite|FileShare.Delete))
                    using(var sr=new StreamReader(fs))log=sr.ReadToEnd();
                    var m=Regex.Matches(log,@"Init Wii U memory space \(base: 0x([0-9a-fA-F]+)");
                    var c=Regex.Matches(log,@"Applying patch group 'MH3U_QuestStats_US_v32' \(Codecave: ([0-9a-fA-F]+)-");
                    if(m.Count==0||c.Count==0)continue;
                    long at=Convert.ToInt64(m[m.Count-1].Groups[1].Value,16)+Convert.ToInt64(c[c.Count-1].Groups[1].Value,16);
                    handle=OpenProcess(0x1010,false,p.Id);if(handle==IntPtr.Zero)continue;
                    byte[] b=Read(at,SizeBytes);
                    if(QuestSnapshot.Parse(b)!=null){game=p;address=at;displayedEpoch=0;return true;}
                    CloseHandle(handle);handle=IntPtr.Zero;
                }
            }catch(Exception){if(handle!=IntPtr.Zero){CloseHandle(handle);handle=IntPtr.Zero;}}
            p.Dispose();
        }
        return false;
    }
    void Tick(){
        if(game==null){if(DateTime.UtcNow<nextAttach)return;nextAttach=DateTime.UtcNow.AddSeconds(2);if(!Attach())return;}
        if(game.HasExited){Detach();subtitle.Text="Cemu closed • last summary retained";return;}
        byte[] before=Read(address,64),data=Read(address,SizeBytes),after=Read(address,64);
        if(before==null||data==null||after==null||U(before,12)!=U(after,12)||U(before,12)!=U(data,12))return;
        var snap=QuestSnapshot.Parse(data);
        if(snap==null||snap.Epoch==0)return;
        if(snap.Phase==0&&(recent==null||recent.Epoch!=snap.Epoch||recent.Phase!=1)){return;}
        bool newQuest=recent==null||recent.Epoch!=snap.Epoch;
        bool newList=newQuest||recent.Monsters.Count!=snap.Monsters.Count;
        recent=snap;
        subtitle.Text=(snap.Phase==1?"Quest in progress":"Quest finished")+"   |   Hunt #"+snap.Epoch+"   |   "+snap.Monsters.Count+" monster(s) recorded";
        if(newList){
            int oldIndex=targets.SelectedIndex;updating=true;targets.Items.Clear();
            targets.Items.Add(snap.Monsters.Any(x=>x.Target)?"All quest targets":"All recorded monsters");
            foreach(var m in snap.Monsters)targets.Items.Add(m.Label);
            targets.SelectedIndex=newQuest?0:Math.Max(0,Math.Min(oldIndex,targets.Items.Count-1));updating=false;
        }
        Render();
        if(snap.Phase!=1&&snap.Epoch!=displayedEpoch&&snap.Monsters.Count>0){displayedEpoch=snap.Epoch;Show();TopMost=true;tray.ShowBalloonTip(4000,"Quest damage summary","Your hunt report is ready.",ToolTipIcon.Info);}
    }
    MonsterRow Selection(){
        if(recent==null)return null;
        if(targets.SelectedIndex>0&&targets.SelectedIndex<=recent.Monsters.Count)return recent.Monsters[targets.SelectedIndex-1];
        return recent.Combine(recent.Monsters.Any(x=>x.Target)?recent.Monsters.Where(x=>x.Target):recent.Monsters);
    }
    void Render(){
        var r=Selection();chart.Row=r;chart.LocalSlot=recent==null?99:recent.LocalSlot;chart.Invalidate();export.Enabled=r!=null&&r.Total>0;
        summary.Text=r==null?"":r.Total.ToString("N0")+" recorded damage   •   "+r.Highest.Max().ToString("N0")+" highest hit   •   "+r.Hits.Sum().ToString("N0")+" hits";
        if(recent!=null&&recent.Overflow!=0)note.Text="Monster tracking capacity exceeded; summary is incomplete.";
        else note.Text="Damage records include overkill. Percentage of max HP and damage share are separate; status ownership uses the latest recorded buildup; uncaptured network damage may be absent.";
    }
    void Export(){
        var row=Selection();if(row==null)return;
        using(var d=new SaveFileDialog{Filter="CSV file|*.csv",FileName="MH3U-hunt-"+recent.Epoch+"-damage.csv"}){
            if(d.ShowDialog()!=DialogResult.OK)return;
            using(var f=new StreamWriter(d.FileName)){
                f.WriteLine("Player,RecordedDamage,StatusDamage,BiggestHit,Hits,DamageSharePercent,MaxHPPercent");
                for(int p=0;p<5;p++)f.WriteLine(String.Join(",",new[]{DamageChart.Player(p,recent.LocalSlot),row.Damage[p].ToString(),row.Status[p].ToString(),row.Highest[p].ToString(),row.Hits[p].ToString(),(row.Total==0?0:row.Damage[p]*100.0/row.Total).ToString("0.00",CultureInfo.InvariantCulture),(row.Hp==0?0:row.Damage[p]*100.0/row.Hp).ToString("0.00",CultureInfo.InvariantCulture)}));
            }
        }
    }
    protected override void Dispose(bool disposing){if(disposing){timer.Dispose();tray.Dispose();Detach();}base.Dispose(disposing);}
    [STAThread]static void Main(string[] args){
        SetProcessDPIAware();Application.EnableVisualStyles();
        if(args.Length>0&&args[0]=="--self-test"){
            var b=new byte[SizeBytes];Action<int,uint> put=(i,v)=>{b[i]=(byte)(v>>24);b[i+1]=(byte)(v>>16);b[i+2]=(byte)(v>>8);b[i+3]=(byte)v;};
            put(0,0x51535453);put(4,0x4D483355);put(8,2);put(16,1);put(20,2);put(36,8);put(40,3);put(64,1);put(76,3);put(80,2000);put(88,1000);put(92,500);put(108,301);put(112,199);put(128,5);put(132,3);
            var q=QuestSnapshot.Parse(b);var t=q.Combine(q.Monsters);
            if(t.Total!=1500||t.Hp!=2000||t.Highest.Max()!=301||!q.Monsters[0].Target||t.Damage[0]*100/t.Hp!=50)throw new Exception("Report self-test failed");
            using(var w=new QuestWindow(null)){w.timer.Stop();w.recent=q;w.targets.Items.Add("All quest targets");w.targets.SelectedIndex=0;w.Render();}
            return;
        }
        bool first;
        string exe=args.FirstOrDefault(x=>x!="--background");
        string key=exe==null?"auto":Path.GetFullPath(exe).ToUpperInvariant();
        using(var sha=System.Security.Cryptography.SHA256.Create())
        using(var mutex=new System.Threading.Mutex(true,@"Local\MH3U_QuestStats_"+Convert.ToBase64String(sha.ComputeHash(System.Text.Encoding.UTF8.GetBytes(key))).Replace('/','_').Replace('+','-'),out first)){
            if(!first)return;
            var window=new QuestWindow(exe);
            if(args.Contains("--background"))window.Shown+=delegate{window.Hide();};
            Application.Run(window);
        }
    }
}

