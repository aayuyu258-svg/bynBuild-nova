import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';

const adminPin = '2468';
const creatorCredit = 'المبرمج سيف ميديا';
const seed = [
 {'id':'s1','title':'مساحة عمل هادئة','desc':'أفكار بسيطة لمساحة تساعد على التركيز','cat':'الديكور','url':'https://images.unsplash.com/photo-1497366754035-f200968a6e72?w=900','source':'https://unsplash.com'},
 {'id':'s2','title':'ألوان دافئة','desc':'لوحة ألوان مستوحاة من الطبيعة','cat':'التصميم','url':'https://images.unsplash.com/photo-15133685527-1b2f5a6b0f8?w=900','source':'https://unsplash.com'},
 {'id':'s3','title':'سيارة بتفاصيل أنيقة','desc':'إلهام للتصوير والستايل','cat':'السيارات','url':'https://images.unsplash.com/photo-1492144534655-ae79c964c9d7?w=900','source':'https://unsplash.com'},
 {'id':'s4','title':'قهوة الصباح','desc':'لحظات هادئة وتفاصيل جميلة','cat':'أسلوب الحياة','url':'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=900','source':'https://unsplash.com'},
 {'id':'s5','title':'طبيعة minimal','desc':'بساطة وتوازن بصري','cat':'التصوير','url':'https://images.unsplash.com/photo-1470770841072-f978cf4d019e?w=900','source':'https://unsplash.com'},
 {'id':'s6','title':'تصميم عصري','desc':'أفكار لمشاريع إبداعية','cat':'التصميم','url':'https://images.unsplash.com/photo-1507238691740-187a5b1d37b8?w=900','source':'https://unsplash.com'},
 {'id':'s7','title':'ألوان الطبيعة','desc':'إلهام بألوان متوازنة','cat':'الفن','url':'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=900','source':'https://unsplash.com'},
 {'id':'s8','title':'رحلة جديدة','desc':'أماكن تستحق الاكتشاف','cat':'السفر','url':'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=900','source':'https://unsplash.com'},
];

void main() => runApp(const NovaApp());

class NovaApp extends StatefulWidget { const NovaApp({super.key}); @override State<NovaApp> createState()=>_NovaAppState(); }
class _NovaAppState extends State<NovaApp> {
 bool dark=false,ready=false; List<Map<String,dynamic>> posts=[]; List<String> categories=['الكل','التصميم','خلفيات','الأزياء','الديكور','السيارات','التقنية','التصوير','الفن','الطعام','السفر','الألعاب','أسلوب الحياة']; Set<String> saved={},liked={}; List<Map<String,dynamic>> boards=[{'name':'المفضلة','private':true,'items':[]}]; String announcement='';
 @override void initState(){super.initState();load();}
 Future<void> load() async {final p=await SharedPreferences.getInstance(); setState((){dark=p.getBool('dark')??false; posts=(p.getString('posts')==null?seed:jsonDecode(p.getString('posts')!)).map<Map<String,dynamic>>((e)=>Map<String,dynamic>.from(e)).toList(); categories=List<String>.from(jsonDecode(p.getString('cats')??jsonEncode(categories))); saved=Set<String>.from(jsonDecode(p.getString('saved')??'[]')); liked=Set<String>.from(jsonDecode(p.getString('liked')??'[]')); boards=(jsonDecode(p.getString('boards')??jsonEncode(boards))).map<Map<String,dynamic>>((e)=>Map<String,dynamic>.from(e)).toList(); announcement=p.getString('announcement')??'';ready=true;});}
 Future<void> persist() async {final p=await SharedPreferences.getInstance(); await p.setBool('dark',dark);await p.setString('posts',jsonEncode(posts));await p.setString('cats',jsonEncode(categories));await p.setString('saved',jsonEncode(saved.toList()));await p.setString('liked',jsonEncode(liked.toList()));await p.setString('boards',jsonEncode(boards));await p.setString('announcement',announcement);}
 @override Widget build(BuildContext context){final scheme=ColorScheme.fromSeed(seedColor:const Color(0xff6558d3),brightness:dark?Brightness.dark:Brightness.light);return MaterialApp(debugShowCheckedModeBanner:false,theme:ThemeData(colorScheme:scheme,useMaterial3:true,scaffoldBackgroundColor:dark?const Color(0xff111217):const Color(0xfff7f7fa),fontFamily:'Roboto'),home:ready?MainShell(state:this):const Scaffold(body:Center(child:CircularProgressIndicator())));}
}
class MainShell extends StatefulWidget {final _NovaAppState state;const MainShell({required this.state});@override State<MainShell> createState()=>_MainShellState();}
class _MainShellState extends State<MainShell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final pages = [ExplorePage(s), SearchPage(s), BoardsPage(s), ProfilePage(s)];
    return Scaffold(
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'اكتشف'),
          NavigationDestination(icon: Icon(Icons.search), label: 'بحث'),
          NavigationDestination(icon: Icon(Icons.bookmarks_outlined), selectedIcon: Icon(Icons.bookmarks), label: 'لوحات'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حساب'),
        ],
      ),
    );
  }
}

class ExplorePage extends StatefulWidget{final _NovaAppState s;const ExplorePage(this.s);@override State<ExplorePage> createState()=>_ExplorePageState();}
class _ExplorePageState extends State<ExplorePage>{String cat='الكل';@override Widget build(BuildContext context){final s=widget.s;final filtered=s.posts.where((p)=>cat=='الكل'||p['cat']==cat).toList();return SafeArea(child:CustomScrollView(slivers:[SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.fromLTRB(18,18,18,10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[const Text('NOVA',style:TextStyle(fontWeight:FontWeight.w900,fontSize:27,letterSpacing:2)),const Spacer(),IconButton(onPressed:()=>setState(()=>s.dark=!s.dark),icon:Icon(s.dark?Icons.light_mode_outlined:Icons.dark_mode_outlined))]),const Text('مساحة أفكارك، بشكل أجمل',style:TextStyle(fontSize:18,fontWeight:FontWeight.w700)),const SizedBox(height:12),if(s.announcement.isNotEmpty)Container(width:double.infinity,padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Theme.of(context).colorScheme.primaryContainer,borderRadius:BorderRadius.circular(14)),child:Text(s.announcement)),SizedBox(height:42,child:ListView(scrollDirection:Axis.horizontal,children:s.categories.map((c)=>Padding(padding:const EdgeInsets.only(left:7),child:ChoiceChip(label:Text(c),selected:cat==c,onSelected:(_)=>setState(()=>cat=c)))).toList())),const SizedBox(height:8)]))),SliverPadding(padding:const EdgeInsets.symmetric(horizontal:12),sliver:SliverMasonryGrid.count(crossAxisCount:2,mainAxisSpacing:10,crossAxisSpacing:10,childCount:filtered.length, itemBuilder:(context,i)=>PostCard(s: s,post:filtered[i])))]));}}

class PostCard extends StatelessWidget{final _NovaAppState s;final Map<String,dynamic> post;const PostCard({required this.s,required this.post});@override Widget build(BuildContext context){final id=post['id'].toString();return Card(clipBehavior:Clip.antiAlias,elevation:0,color:Theme.of(context).colorScheme.surfaceContainerHighest,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>DetailPage(s,post))),child:ClipRRect(borderRadius:BorderRadius.circular(18),child:CachedNetworkImage(imageUrl:post['url']??'',fit:BoxFit.cover,placeholder:(_,__)=>Container(height:160,color:Theme.of(context).colorScheme.surfaceContainerHigh,child:const Center(child:CircularProgressIndicator(strokeWidth:2))),errorWidget:(_,__,___)=>Container(height:160,color:Theme.of(context).colorScheme.surfaceContainerHigh,child:const Icon(Icons.broken_image_outlined))))),Padding(padding:const EdgeInsets.fromLTRB(9,8,9,2),child:Text(post['title']??'',maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w700))),Row(children:[IconButton(visualDensity:VisualDensity.compact,icon:Icon(s.saved.contains(id)?Icons.bookmark:Icons.bookmark_border,size:20),onPressed:()async{if(s.saved.contains(id)){s.saved.remove(id);}else{s.saved.add(id);}await s.persist();(context as Element).markNeedsBuild();}),IconButton(visualDensity:VisualDensity.compact,icon:Icon(s.liked.contains(id)?Icons.favorite:Icons.favorite_border,size:20,color:s.liked.contains(id)?Colors.red:null),onPressed:()async{if(s.liked.contains(id)){s.liked.remove(id);}else{s.liked.add(id);}await s.persist();(context as Element).markNeedsBuild();})]) ]));}}
class DetailPage extends StatelessWidget{final _NovaAppState s;final Map<String,dynamic> post;const DetailPage(this.s,this.post);@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('الفكرة')),body:ListView(padding:const EdgeInsets.all(16),children:[ClipRRect(borderRadius:BorderRadius.circular(22),child:CachedNetworkImage(imageUrl:post['url']??'',errorWidget:(_,__,___)=>const Icon(Icons.image_not_supported),placeholder:(_,__)=>const LinearProgressIndicator())),const SizedBox(height:15),Text(post['title']??'',style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),Text(post['desc']??''),const SizedBox(height:12),Wrap(spacing:8,children:[FilledButton.icon(onPressed:()async{final id=post['id'].toString();s.saved.add(id);await s.persist();ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم الحفظ')));},icon:const Icon(Icons.bookmark_add),label:const Text('حفظ')),OutlinedButton.icon(onPressed:()=>Share.share('${post['title']}\n${post['url']}'),icon:const Icon(Icons.share),label:const Text('مشاركة')),OutlinedButton.icon(onPressed:()=>launchUrl(Uri.parse(post['source']??post['url'])),icon:const Icon(Icons.open_in_new),label:const Text('المصدر'))]),const SizedBox(height:12),Text('التصنيف: ${post['cat']??''}') ]));}

class SearchPage extends StatefulWidget{final _NovaAppState s;const SearchPage(this.s);@override State<SearchPage> createState()=>_SearchPageState();}
class _SearchPageState extends State<SearchPage>{String q='';@override Widget build(BuildContext context){final results=widget.s.posts.where((p)=>(p['title'].toString()+p['desc'].toString()+p['cat'].toString()).toLowerCase().contains(q.toLowerCase())).toList();return SafeArea(child:Column(children:[Padding(padding:const EdgeInsets.all(16),child:TextField(onChanged:(v)=>setState(()=>q=v),decoration:InputDecoration(hintText:'ابحث عن فكرة، لون، تصنيف...',prefixIcon:const Icon(Icons.search),filled:true,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none)))),Expanded(child:q.isEmpty?Center(child:Text('اكتب كلمة للبحث في ${widget.s.posts.length} فكرة',style:Theme.of(context).textTheme.titleMedium)):GridView.builder(padding:const EdgeInsets.all(12),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,crossAxisSpacing:10,mainAxisSpacing:10,childAspectRatio:.72),itemCount:results.length,itemBuilder:(_,i)=>PostCard(s:widget.s,post:results[i]))) ]));}}

class BoardsPage extends StatefulWidget{final _NovaAppState s;const BoardsPage(this.s);@override State<BoardsPage> createState()=>_BoardsPageState();}
class _BoardsPageState extends State<BoardsPage>{@override Widget build(BuildContext context){final s=widget.s;return Scaffold(appBar:AppBar(title:const Text('لوحاتي'),actions:[IconButton(onPressed:()=>newBoard(context,s),icon:const Icon(Icons.add))]),body:ListView(padding:const EdgeInsets.all(14),children:[...s.boards.map((b)=>Card(child:ListTile(leading:const Icon(Icons.folder_special_outlined),title:Text(b['name']),subtitle:Text('${(b['items'] as List).length} محفوظات • ${b['private']?'خاصة':'عامة'}'),trailing:IconButton(icon:const Icon(Icons.more_vert),onPressed:()=>boardOptions(context,s,b)),onTap:()=>showBoard(context,s,b)))),const SizedBox(height:8),const Text('المحفوظات',style:TextStyle(fontWeight:FontWeight.bold)),Wrap(children:s.saved.map((id){final matches=s.posts.where((p)=>p['id']==id);final p=matches.isEmpty?null:matches.first;return p==null?const SizedBox():Padding(padding:const EdgeInsets.all(4),child:SizedBox(width:120,child:PostCard(s:s,post:p)));}).toList())]));}}
Future<void> newBoard(BuildContext c,_NovaAppState s)async{final ctrl=TextEditingController();final name=await showDialog<String>(context:c,builder:(_)=>AlertDialog(title:const Text('لوحة جديدة'),content:TextField(controller:ctrl,decoration:const InputDecoration(hintText:'اسم اللوحة')),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(c,ctrl.text.trim()),child:const Text('إنشاء'))]));if(name!=null&&name.isNotEmpty){s.boards.add({'name':name,'private':true,'items':[]});await s.persist();}}
void boardOptions(BuildContext c,_NovaAppState s,Map b){showModalBottomSheet(context:c,builder:(_)=>Wrap(children:[ListTile(title:Text(b['name']),leading:const Icon(Icons.folder)),ListTile(leading:const Icon(Icons.edit),title:const Text('تعديل الاسم'),onTap:(){Navigator.pop(c);renameBoard(c,s,b);}),ListTile(leading:const Icon(Icons.delete_outline),title:const Text('حذف اللوحة'),onTap:()async{Navigator.pop(c);s.boards.remove(b);await s.persist();})]));}
Future<void> renameBoard(BuildContext c,_NovaAppState s,Map b)async{final ctrl=TextEditingController(text:b['name']);final v=await showDialog<String>(context:c,builder:(_)=>AlertDialog(title:const Text('تعديل اللوحة'),content:TextField(controller:ctrl),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(c,ctrl.text),child:const Text('حفظ'))]));if(v!=null&&v.trim().isNotEmpty){b['name']=v.trim();await s.persist();}}
Future<void> showBoard(BuildContext c,_NovaAppState s,Map b)async{await showDialog(context:c,builder:(_)=>AlertDialog(title:Text(b['name']),content:Text('هذه اللوحة تحتوي على ${(b['items'] as List).length} عنصر.')),);}

class ProfilePage extends StatelessWidget{final _NovaAppState s;const ProfilePage(this.s);@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('حسابك')),body:ListView(padding:const EdgeInsets.all(16),children:[const CircleAvatar(radius:42,child:Icon(Icons.person,size:45)),const SizedBox(height:10),const Center(child:Text('مستخدم NOVA',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold))),const Center(child:Text('حساب محلي')),const SizedBox(height:6),const Center(child:Text(creatorCredit,style:TextStyle(fontWeight:FontWeight.w700,color:Color(0xff7667e8)))),const SizedBox(height:18),Card(child:ListTile(leading:const Icon(Icons.download_for_offline_outlined),title:const Text('تنزيل الفيديوهات'),subtitle:const Text('حفظ ملفات الفيديو المتاحة برابط مباشر'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VideoDownloadPage())))),Card(child:ListTile(leading:const Icon(Icons.admin_panel_settings),title:const Text('لوحة الإدارة'),subtitle:const Text('إدارة محتوى وإعدادات محلية'),onTap:()=>adminLogin(context,s))),Card(child:ListTile(leading:const Icon(Icons.palette_outlined),title:const Text('المظهر'),trailing:Text(s.dark?'داكن':'فاتح'),onTap:()=>s.setState(()=>s.dark=!s.dark))),Card(child:ListTile(leading:const Icon(Icons.update),title:const Text('التحديثات'),subtitle:Text(s.announcement.isEmpty?'لا توجد رسائل تحديث':s.announcement))),Card(child:ListTile(leading:const Icon(Icons.info_outline),title:const Text('حول NOVA'),subtitle:const Text('NOVA • المبرمج سيف ميديا')))]));}
Future<void> adminLogin(BuildContext c,_NovaAppState s)async{final ctrl=TextEditingController();final pin=await showDialog<String>(context:c,builder:(_)=>AlertDialog(title:const Text('دخول الأدمن'),content:TextField(controller:ctrl,obscureText:true,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'رمز الإدارة')),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(c,ctrl.text),child:const Text('دخول'))]));if(pin==adminPin&&c.mounted)Navigator.push(c,MaterialPageRoute(builder:(_)=>AdminPage(s)));else if(pin!=null&&c.mounted)ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content:Text('رمز غير صحيح')));}

class AdminPage extends StatefulWidget{final _NovaAppState s;const AdminPage(this.s);@override State<AdminPage> createState()=>_AdminPageState();}
class _AdminPageState extends State<AdminPage>{@override Widget build(BuildContext context){final s=widget.s;return Scaffold(appBar:AppBar(title:const Text('NOVA • الإدارة')),body:ListView(padding:const EdgeInsets.all(14),children:[GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,childAspectRatio:1.5,children:[stat('المنشورات',s.posts.length),stat('التصنيفات',s.categories.length),stat('المحفوظات',s.saved.length),stat('اللوحات',s.boards.length)]),const SizedBox(height:12),const Text('إدارة المحتوى',style:TextStyle(fontWeight:FontWeight.bold)),FilledButton.icon(onPressed:()=>addPost(context,s),icon:const Icon(Icons.add_photo_alternate_outlined),label:const Text('إضافة منشور (رابط صورة)')),OutlinedButton.icon(onPressed:()=>manageCats(context,s),icon:const Icon(Icons.category_outlined),label:const Text('إدارة التصنيفات')),OutlinedButton.icon(onPressed:()=>updateAnnouncement(context,s),icon:const Icon(Icons.campaign_outlined),label:const Text('رسالة تحديث / إعلان')),OutlinedButton.icon(onPressed:()=>toggleTheme(s),icon:const Icon(Icons.color_lens_outlined),label:const Text('تبديل مظهر التطبيق')),const SizedBox(height:12),const Text('المنشورات (عينة/محلية)',style:TextStyle(fontWeight:FontWeight.bold)),...s.posts.map((p)=>ListTile(title:Text(p['title']),subtitle:Text(p['cat']),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{s.posts.remove(p);await s.persist();setState((){});}))) ]));}
Widget stat(String label,int n)=>Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text('$n',style:const TextStyle(fontSize:26,fontWeight:FontWeight.bold)),Text(label)])));
void toggleTheme(_NovaAppState s){s.setState(()=>s.dark=!s.dark);}
}
Future<void> addPost(BuildContext c,_NovaAppState s)async{final title=TextEditingController(),desc=TextEditingController(),url=TextEditingController(),cat=TextEditingController(text:s.categories.firstWhere((e)=>e!='الكل',orElse:()=> 'عام'));final ok=await showDialog<bool>(context:c,builder:(_)=>AlertDialog(title:const Text('إضافة منشور'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:title,decoration:const InputDecoration(labelText:'العنوان')),TextField(controller:desc,decoration:const InputDecoration(labelText:'الوصف')),TextField(controller:url,decoration:const InputDecoration(labelText:'رابط الصورة HTTPS')),TextField(controller:cat,decoration:const InputDecoration(labelText:'التصنيف'))])),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('إضافة'))]));if(ok==true&&title.text.trim().isNotEmpty&&Uri.tryParse(url.text)?.hasAbsolutePath==true){s.posts.insert(0,{'id':'p${DateTime.now().millisecondsSinceEpoch}','title':title.text.trim(),'desc':desc.text.trim(),'cat':cat.text.trim(),'url':url.text.trim(),'source':url.text.trim()});if(!s.categories.contains(cat.text.trim()))s.categories.add(cat.text.trim());await s.persist();}}
Future<void> manageCats(BuildContext c,_NovaAppState s)async{final ctrl=TextEditingController();await showDialog(context:c,builder:(_)=>AlertDialog(title:const Text('التصنيفات'),content:Column(mainAxisSize:MainAxisSize.min,children:[SizedBox(height:220,width:300,child:ListView(children:s.categories.where((x)=>x!='الكل').map((x)=>ListTile(title:Text(x),trailing:IconButton(icon:const Icon(Icons.delete),onPressed:()async{s.categories.remove(x);await s.persist();}))).toList())),TextField(controller:ctrl,decoration:const InputDecoration(labelText:'تصنيف جديد'))]),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('إغلاق')),FilledButton(onPressed:()async{if(ctrl.text.trim().isNotEmpty&&!s.categories.contains(ctrl.text.trim()))s.categories.add(ctrl.text.trim());await s.persist();Navigator.pop(c);},child:const Text('إضافة'))]));}
Future<void> updateAnnouncement(BuildContext c,_NovaAppState s)async{final ctrl=TextEditingController(text:s.announcement);final v=await showDialog<String>(context:c,builder:(_)=>AlertDialog(title:const Text('رسالة تحديث'),content:TextField(controller:ctrl,maxLines:3,decoration:const InputDecoration(hintText:'رسالة تظهر في الصفحة الرئيسية')),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(c,ctrl.text),child:const Text('نشر'))]));if(v!=null){s.announcement=v;await s.persist();}}


class VideoDownloadPage extends StatefulWidget {
  const VideoDownloadPage({super.key});
  @override State<VideoDownloadPage> createState() => _VideoDownloadPageState();
}

class _VideoDownloadPageState extends State<VideoDownloadPage> {
  final _url = TextEditingController();
  bool _busy = false;
  double _progress = 0;
  String _status = 'ألصق رابط ملف فيديو مباشر بصيغة MP4 أو رابطاً عاماً مباشراً.';

  Future<void> _download() async {
    final uri = Uri.tryParse(_url.text.trim());
    if (uri == null || !uri.hasScheme || !['http', 'https'].contains(uri.scheme)) {
      setState(() => _status = 'يرجى إدخال رابط HTTPS أو HTTP صحيح.');
      return;
    }
    setState(() { _busy = true; _progress = 0; _status = 'جارٍ الاتصال بالرابط...'; });
    final client = http.Client();
    File? tempFile;
    try {
      final request = http.Request('GET', uri)..followRedirects = true;
      final response = await client.send(request).timeout(const Duration(seconds: 35));
      final type = response.headers['content-type']?.toLowerCase() ?? '';
      final path = uri.path.toLowerCase();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('الخادم أعاد الحالة ${response.statusCode}.');
      }
      if (!(type.startsWith('video/') || path.endsWith('.mp4') || path.endsWith('.webm') || path.endsWith('.mov') || path.endsWith('.m4v'))) {
        throw Exception('هذا الرابط لا يبدو ملف فيديو مباشراً. استخدم رابط MP4 مباشر، وليس رابط صفحة Pinterest.');
      }
      final dir = await getTemporaryDirectory();
      final ext = path.endsWith('.webm') ? 'webm' : path.endsWith('.mov') ? 'mov' : 'mp4';
      final name = 'NOVA_video_${DateTime.now().millisecondsSinceEpoch}.$ext';
      tempFile = File('${dir.path}/$name');
      final sink = tempFile.openWrite();
      var received = 0;
      final total = response.contentLength ?? 0;
      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (mounted && total > 0) setState(() { _progress = received / total; _status = 'جارٍ التنزيل ${(100 * _progress).toStringAsFixed(0)}%'; });
      }
      await sink.flush();
      await sink.close();
      if (received == 0) throw Exception('ملف الفيديو فارغ.');
      if (!mounted) return;
      setState(() => _status = 'اكتمل التنزيل. اختر مكان حفظ الفيديو.');
      final savedPath = await FlutterFileDialog.saveFile(params: SaveFileDialogParams(sourceFilePath: tempFile.path, fileName: name));
      if (!mounted) return;
      setState(() => _status = savedPath == null ? 'تم التنزيل المؤقت، لكن أُلغي اختيار مكان الحفظ.' : 'تم حفظ الفيديو بنجاح.');
    } catch (e) {
      if (mounted) setState(() => _status = 'تعذر تنزيل الفيديو: ${e.toString().replaceFirst('Exception: ', '')}');
    } finally {
      client.close();
      if (tempFile != null && await tempFile.exists()) { try { await tempFile.delete(); } catch (_) {} }
      if (mounted) setState(() => _busy = false);
    }
  }

  @override void dispose() { _url.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('تنزيل الفيديوهات')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [Color(0xff21165f), Color(0xff5140b7), Color(0xff1686bd)])), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.video_library_outlined, color: Colors.white, size: 42), SizedBox(height: 12), Text('NOVA Video Saver', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)), Text('احفظ الفيديوهات التي تملك حق تنزيلها أو يسمح مصدرها بذلك.', style: TextStyle(color: Colors.white70))]),),
      const SizedBox(height: 22), TextField(controller: _url, keyboardType: TextInputType.url, decoration: const InputDecoration(labelText: 'رابط الفيديو المباشر', hintText: 'https://example.com/video.mp4', prefixIcon: Icon(Icons.link), border: OutlineInputBorder()),),
      const SizedBox(height: 14), FilledButton.icon(onPressed: _busy ? null : _download, icon: _busy ? const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)) : const Icon(Icons.download), label: Text(_busy ? 'جارٍ التنزيل...' : 'تنزيل الفيديو')),
      if (_busy && _progress > 0) ...[const SizedBox(height:12), LinearProgressIndicator(value: _progress)],
      const SizedBox(height: 14), Text(_status, textAlign: TextAlign.center),
      const SizedBox(height: 18), const Card(child: Padding(padding: EdgeInsets.all(14), child: Text('ملاحظة: تنزيل روابط صفحات Pinterest أو المحتوى المحمي بتسجيل الدخول أو DRM غير مدعوم. استخدم رابط ملف فيديو مباشر ومتاحاً للعامة وبإذن صاحبه.'))),
      const SizedBox(height: 24), const Center(child: Text(creatorCredit, style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xff7667e8))))
    ]),
  );
}
