import 'dart:convert';
import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

void main() => runApp(const MaterialApp(home: Shelf()));

class Shelf extends StatefulWidget {
  const Shelf({super.key});
  @override
  State<Shelf> createState() => _ShelfState();
}

class _ShelfState extends State<Shelf> {
  late final Future<Directory> library = getApplicationDocumentsDirectory().then(
    (root) => Directory('${root.path}/books').create(recursive: true),
  );
  late Future<List<File>> books = load();
  Future<List<File>> load() async {
    final entries = await (await library).list().where((e) => e is File && e.path.endsWith('.txt')).cast<File>().toList();
    return entries..sort((a,b) => a.path.compareTo(b.path));
  }
  Future<void> importBook() async {
    try {
      final pick = await openFile(acceptedTypeGroups: [const XTypeGroup(label:'TXT',extensions:['txt'],mimeTypes:['text/plain'],uniformTypeIdentifiers:['public.plain-text'])]);
      if (pick == null) return;
      final bytes = await pick.readAsBytes();
      if (utf8.decode(bytes).trim().isEmpty) throw const FormatException('文件为空');
      final name = pick.name.split(RegExp(r'[/\\]')).last.replaceFirst(RegExp(r'\.txt$',caseSensitive:false),'');
      final file = File('${(await library).path}/$name.txt');
      if(await file.exists()) throw const FormatException('书架中已有同名书籍');
      final temp = File('${file.path}.import');
      await temp.writeAsBytes(bytes,flush:true);
      await temp.rename(file.path);
      if(mounted) setState(() { books = load(); });
    } catch(e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('导入失败：$e')));
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar:AppBar(title:const Text('书架'),actions:[IconButton(tooltip:'导入本地书籍',icon:const Icon(Icons.file_open),onPressed:importBook)]),
    body:FutureBuilder<List<File>>(future:books,builder:(context,snapshot){
      if(snapshot.hasError) return Center(child:Text('读取书架失败：${snapshot.error}'));
      final items=snapshot.data;
      if(items==null) return const Center(child:CircularProgressIndicator());
      if(items.isEmpty) return Center(child:TextButton(onPressed:importBook,child:const Text('导入本地书籍')));
      return ListView.builder(itemCount:items.length,itemBuilder:(context,index){
        final book=items[index];
        return ListTile(title:Text(book.uri.pathSegments.last.replaceFirst(RegExp(r'\.txt$'),'')),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>Reader(file:book))));
      });
    }),
  );
}

class Reader extends StatefulWidget {
  final File file;
  const Reader({super.key,required this.file});
  @override
  State<Reader> createState()=>_ReaderState();
}

class _ReaderState extends State<Reader> {
  final pages=<String>[];
  final titles=<String>[];
  int page=0;
  double offset=0;
  late ScrollController scroll;
  late final ready=load();
  late final position=File('${widget.file.path}.position');
  Future<void> load() async {
    final content=(await widget.file.readAsString()).replaceAll('\r\n','\n').replaceAll('\r','\n');
    final headings=RegExp(r'^[ 　\t]{0,4}(?:序章|楔子|正文(?!完|结)|终章|后记|尾声|番外|第[ 　\t]{0,4}[\d〇零一二两三四五六七八九十百千万壹贰叁肆伍陆柒捌玖拾佰仟]+[ 　\t]{0,4}(?:章|节(?!课)|卷|集(?![合和])|部(?![分赛游])|篇(?!张))).{0,30}$',multiLine:true).allMatches(content).toList();
    final starts=[0,...headings.map((m)=>m.start).where((i)=>i>0),content.length];
    final names={for(final m in headings)m.start:m.group(0)!.trim()};
    for(int i=0;i<starts.length-1;i++){
      final section=content.substring(starts[i],starts[i+1]).trim();
      if(section.isEmpty) continue;
      titles.add(names[starts[i]]??(headings.isEmpty?'正文':'前言'));
      pages.add(section);
    }
    if(pages.isEmpty) throw const FormatException('书籍内容为空');
    if(await position.exists()){
      final saved=(await position.readAsString()).split('\n');
      page=(int.tryParse(saved.first)??0).clamp(0,pages.length-1);
      final value=double.tryParse(saved.last)??0;
      offset=value.isFinite && value>=0?value:0;
    }
    scroll=ScrollController(initialScrollOffset:offset);
    controllerReady=true;
  }
  bool controllerReady=false;
  void save(){
    if(!controllerReady || !scroll.hasClients) return;
    final temp=File('${position.path}.tmp');
    try {
      temp.writeAsStringSync('$page\n${scroll.offset}');
      temp.renameSync(position.path);
    } on FileSystemException catch(e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('保存进度失败：${e.message}')));
    }
  }
  @override
  void dispose(){if(controllerReady) scroll.dispose();super.dispose();}
  @override
  Widget build(BuildContext context)=>FutureBuilder<void>(future:ready,builder:(context,state){
    if(state.hasError) return Scaffold(appBar:AppBar(),body:Text('打开失败：${state.error}'));
    if(state.connectionState!=ConnectionState.done) return const Scaffold(body:Center(child:CircularProgressIndicator()));
    return Scaffold(appBar:AppBar(title:Text(titles[page])),endDrawer:Drawer(child:SafeArea(child:ListView.builder(itemCount:titles.length,itemBuilder:(context,i)=>ListTile(title:Text(titles[i]),selected:i==page,onTap:(){
      Navigator.pop(context);
      setState(()=>page=i);
      scroll.jumpTo(0);
      save();
    })))),
    body:SafeArea(child:NotificationListener<ScrollEndNotification>(onNotification:(_){save();return false;},child:ListView(controller:scroll,padding:const EdgeInsets.all(16),children:[SelectableText(pages[page],style:const TextStyle(fontSize:20,height:1.6))]))));
  });
}
