
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nub_book_sharing/controller/base_controller.dart';
import 'package:nub_book_sharing/model/response/book_model.dart';
import 'package:nub_book_sharing/model/response/chatuser_model.dart';
import 'package:nub_book_sharing/model/response/slider_model.dart';
import 'package:nub_book_sharing/services/apis.dart';
import 'package:nub_book_sharing/src/presentation/view/component/m_toast.dart';
import 'package:nub_book_sharing/src/utils/constants/m_custom_string_helper.dart';
import 'package:uuid/uuid.dart';

class BookController extends GetxController implements GetxService, BaseController {




  /// for slider
  List<SliderModel> _sliderList = [];
  List<SliderModel> get sliderList => _sliderList;

  bool _isSliderEmpty = true;
  bool get isSliderEmpty => _isSliderEmpty;

  Future getAllSlider() async {
    _sliderList = [];
    var books = await db.collection("slider").get();
    for (var book in books.docs) {
      _sliderList.add(SliderModel.fromJson(book.data()));
    }
    _isSliderEmpty = false;
    update();
  }


  ImagePicker imagePicker = ImagePicker();
  final storage = FirebaseStorage.instance;
  final db = FirebaseFirestore.instance;
  final fAuth = FirebaseAuth.instance;

  String imageUrl = "";
  String pdfUrl = "";
  int index = 0;

  bool isImageUploading = false;
  bool isPdfUploading = false;
  bool isPostUploading = false;

  List<BookModel> _bookDataList = [];
  List<BookModel> get bookDataList => _bookDataList;

  List<BookModel> _searchBookDataList = [];
  List<BookModel> get searchBookDataList => _searchBookDataList;

  bool _isBookEmpty = true;
  bool get isBookEmpty => _isBookEmpty;
  Future getAllBooks() async {
    _bookDataList = [];
    _searchBookDataList = [];
    var books = await db.collection("Books")
        .where('status', isEqualTo: 'complete')
        .get();
    for (var book in books.docs) {
      _bookDataList.add(BookModel.fromJson(book.data()));
      _searchBookDataList.add(BookModel.fromJson(book.data()));
    }
    fetchUsersWhoUploadedBook();
    _isBookEmpty = false;
    update();
  }

  Future getFilterAllBooks(String authorName) async {
    _isBookEmpty = true;
    update();
    _bookDataList = [];
    _searchBookDataList = [];
    var books = await db.collection("Books")
        .where('status', isEqualTo: 'complete')
        .where('topic_name', isEqualTo: authorName)
        .get();
    for (var book in books.docs) {
      _bookDataList.add(BookModel.fromJson(book.data()));
      _searchBookDataList.add(BookModel.fromJson(book.data()));
    }
    fetchUsersWhoUploadedBook();
    _isBookEmpty = false;
    update();
  }




  ///pending books
  List<BookModel> _pendingBookDataList = [];
  List<BookModel> get pendingBookDataList => _pendingBookDataList;

  bool _isPendingBookEmpty = true;
  bool get isPendingBookEmpty => _isPendingBookEmpty;

  Future getPendingAllBooks() async {
    _pendingBookDataList = [];
    QuerySnapshot<Map<String, dynamic>> books;
    if(APIs.me.type!.contains('admin')){
       books = await db.collection("Books").where('status', isEqualTo: 'pending').get();
    }else{
       books = await db.collection('userBook').doc(fAuth.currentUser!.uid).collection("Books").where('status', isEqualTo: 'pending').get();
    }
    for (var book in books.docs) {
      _pendingBookDataList.add(BookModel.fromJson(book.data()));
    }
    fetchUsersWhoUploadedBook();
    _isPendingBookEmpty = false;
    update();
  }


  List<BookModel> _currentUserBooksList = [];
  List<BookModel> get currentUserBooksList => _currentUserBooksList;


  bool _isUserBooksEmpty = true;
  bool get isUserBooksEmpty => _isUserBooksEmpty;
  int _totalUserBooksSize = 0;
  int get totalUserBooksSize => _totalUserBooksSize;
  void getUserBook() async {
    _currentUserBooksList = [];
    var books = await db.collection("userBook").doc(fAuth.currentUser!.uid).collection("Books").where('status', isEqualTo: 'complete').get();
    _totalUserBooksSize = books.docs.length;
    for (var book in books.docs) {
      _currentUserBooksList.add(BookModel.fromJson(book.data()));
    }
    _isUserBooksEmpty = false;
    update();
  }



  /// continue book list
  List<BookModel> _continueBooksList = [];
  List<BookModel> get continueBooksList => _continueBooksList;

  List<BookModel> _searchContinueList = [];
  List<BookModel> get searchContinueList => _searchContinueList;

  bool _isContinueBooksEmpty = true;
  bool get isContinueBooksEmpty => _isContinueBooksEmpty;
  int _continueTotalBooksSize = 0;
  int get continueTotalBooksSize => _continueTotalBooksSize;
  Future getContinueBookList() async {
    _continueBooksList = [];
    _searchContinueList = [];
    var books = await db.collection("continueBook").doc(fAuth.currentUser!.uid).collection("Books").where('status', isEqualTo: 'complete').get();
    _continueTotalBooksSize = books.docs.length;
    for (var book in books.docs) {
      _continueBooksList.add(BookModel.fromJson(book.data()));
      _searchContinueList.add(BookModel.fromJson(book.data()));
    }
    _isContinueBooksEmpty = false;
    update();
  }


  List<BookModel> _authorBooksList = [];
  List<BookModel> get authorBooksList => _authorBooksList;


  bool _isAuthorBooksEmpty = true;
  bool get isAuthorBooksEmpty => _isAuthorBooksEmpty;
  void getAuthorBooks(String userId) async {
    _isAuthorBooksEmpty = true;
    _authorBooksList = [];
    var books = await db.collection("userBook").doc(userId).collection("Books").where('status', isEqualTo: 'complete').get();
    for (var book in books.docs) {
      _authorBooksList.add(BookModel.fromJson(book.data()));
    }
    _isAuthorBooksEmpty = false;
    update();
  }

  DateTime? _selectDate;
  DateTime? get selectDate => _selectDate;

  updateDate(DateTime? value, bool notify) {
    _selectDate = value;
    if (notify) {
      update();
    }
  }

  /// for image uploading
  File? _file;
  File? get file => _file;

  Future<void> pickImage() async{
    XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery);
    _file = File.fromUri(Uri.parse(image!.path));
    if(_file != null){
      uploadImageToFirebase(_file!);
    }
    update();
  }
  // void pickImage() async {
  //   isImageUploading = true;
  //   final XFile? image = await imagePicker.pickImage(source: ImageSource.gallery);
  //   if (image != null) {
  //     uploadImageToFirebase(File(image.path));
  //   }
  //   isImageUploading = false;
  //   update();
  // }

  void uploadImageToFirebase(File image) async {
    var uuid = const Uuid();
    var filename = uuid.v1();
    var storageRef = storage.ref().child("Images/$filename");
    await storageRef.putFile(image);
    //var response = await storageRef.putFile(image);
    String downloadURL = await storageRef.getDownloadURL();
    imageUrl = downloadURL;
    debugPrint("Download URL: $downloadURL");
    isImageUploading = false;
  }

  Future<void> createBook(BookModel bookModel) async {
    isPostUploading = true;
    var uuid = const Uuid();
    update();
    var newBook = BookModel(
      id: uuid.v4(),
      name: fAuth.currentUser!.displayName ?? '',
      email: fAuth.currentUser!.email ?? '',
      photo: APIs.me.profile,
      publisherId: fAuth.currentUser!.uid,
      about: APIs.me.about,
      pushToken: APIs.me.pushToken,
      title: bookModel.name,
      topicName: bookModel.topicName,
      authorName: bookModel.authorName,
      subjectCode: bookModel.subjectCode,
      description: bookModel.description,
      progress: bookModel.progress,
      createAt: bookModel.createAt,
      coverPhoto: imageUrl,
      pdfUrl: pdfUrl,
      isFav: false,
        status: APIs.me.type!.contains('user') ? 'pending' : 'complete'
    );
    await db.collection("Books").add(newBook.toJson());
    addBookInUserDb(newBook);
    isPostUploading = false;
    isPdfUploading = false;
    imageUrl = "";
    _file = null;
    pdfUrl = "";
    APIs.sendAllPushNotification(bookModel.name ?? '','Book added successfully');
    myToast("Book added successfully");
   // getAllBooks();
    getUserBook();
    update();
  }


  ///Update book status
  // for updating user information
   Future<void> updateBookStatus(String status, int index) async {
    DialogHelper.showLoading();
     var books = await db.collection("Books").where('status', isEqualTo: 'pending').get();
    await db.collection('Books').doc(books.docs[index].id).update({
      'status': status,
    });
    DialogHelper.hideLoading();
    update();
  }

  Future<List<ChatUser>> fetchPublishersFromBooks(List<BookModel> books) async {
    final firestore = FirebaseFirestore.instance;

    final Set<String?> publisherIds = books.map((book) => book.publisherId).toSet();
    List<Future<ChatUser>> publisherFutures = publisherIds.map((id) async {
      final publisherSnapshot = await firestore.collection('users').doc(id).get();
      return ChatUser.fromJson(publisherSnapshot.data()!);
    }).toList();

    return Future.wait(publisherFutures);
  }

  List<ChatUser> _authorList = [];
  List<ChatUser> get authorList => _authorList;

  List<ChatUser> _searchAuthorList = [];
  List<ChatUser> get searchAuthorList => _searchAuthorList;

  fetchUsersWhoUploadedBook() async {
    _authorList = await fetchPublishersFromBooks(_bookDataList);
    _searchAuthorList = await fetchPublishersFromBooks(_bookDataList);
    update();
  }

  ChatUser? _authorDetails;
  ChatUser? get authorDetails => _authorDetails;
  getAuthorDetails(String userId) async {
    for(var item in _authorList){
      if(item.id == userId){
        _authorDetails = item;
        break;
      }
    }
    getAuthorBooks(userId);
    //update();
  }



  authorSearch(String query){
    _searchAuthorList.clear();
    if(query.isEmpty){
      update();
    }
    for(var item in _authorList){
      if(item.name!.toUpperCase().startsWith(query) || item.name!.toLowerCase().startsWith(query)){
        _searchAuthorList.add(item);
        break;
      }
    }
    update();
  }




  double _progress = 0;
  double get progress => _progress;
  String pdfFileName = '';
  bool uploading = false;
  double fileSize = 0;

  void pickPDF() async {
    await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    ).then((result) async{
      if (result != null){
        isPdfUploading = true;
        uploading = true;
        pdfFileName = result.files.first.name;
        update();
        File file = File(result.files.first.path!);
        if (file.existsSync()) {
          Uint8List fileBytes = await file.readAsBytes();
          String fileName = result.files.first.name;
          final response = await storage.ref().child("Pdf/$fileName").putData(fileBytes);
          UploadTask uploadTask = response.ref.putFile(file, SettableMetadata(contentType: 'application/pdf'));
          uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
            _progress = (snapshot.bytesTransferred / snapshot.totalBytes);
            fileSize = (snapshot.totalBytes / 1024);
            update();
          });
          final downloadURL = await response.ref.getDownloadURL();
            await uploadTask.whenComplete(() {
              uploading = false;
              if(isPdfUploading){
                pdfUrl = downloadURL;
                //myToast('File uploaded successfully');
              }
              update();
            });
        } else {
          debugPrint("File does not exist");
        }
      } else {
        debugPrint("No file selected");
      }
    });
    update();
  }



  setProgress(double val){
    _progress = val;
    update();
  }
  deletePDFFile(){
    _progress = 0;
    isPdfUploading = false;
    uploading = false;
    pdfUrl = '';
    update();
  }

  void addBookInUserDb(BookModel book) async {
    await db.collection("userBook").doc(fAuth.currentUser!.uid).collection("Books").add(book.toJson());
  }


  void addContinueBook(BookModel book) async {
    int duplicateIndex = checkDuplicacy(book.id ?? '0');
    if (duplicateIndex == -1) {
      await db.collection("continueBook").doc(fAuth.currentUser!.uid).collection("Books").add(book.toJson());
    }
    update();
  }

  int checkDuplicacy(String id) {
    for (int i = 0; i < _continueBooksList.length; i++) {
      if (_continueBooksList[i].id!.contains(id)) {
        return i;
      }
    }
    return -1;
  }

  void updateProgressbar(double progress) async {
    QuerySnapshot snap = await db.collection("continueBook").doc(fAuth.currentUser!.uid).collection('Books').where('status', isEqualTo: 'complete').get();
    for (var element in snap.docs) {
      await db.collection('continueBook').doc(fAuth.currentUser!.uid).collection('Books').doc(element.id).update({
        "progress" : progress
      });
      break;
    }
  }



  ///search all data
  searchAllUsers(String query){
    _searchAuthorList = [];
    _searchContinueList = [];
    _searchBookDataList = [];
    if(query.isEmpty){
      update();
    }
    for(var item in _authorList){
      if(item.name!.toUpperCase().startsWith(query) || item.name!.toLowerCase().startsWith(query)){
        _searchAuthorList.add(item);
        break;
      }
    }

    for(var item in _continueBooksList){
      if(item.name!.toUpperCase().startsWith(query) || item.name!.toLowerCase().startsWith(query)){
        _searchContinueList.add(item);
        break;
      }
    }

    for(var item in _bookDataList){
      if(item.name!.toUpperCase().startsWith(query) || item.name!.toLowerCase().startsWith(query)){
        _searchBookDataList.add(item);
        break;
      }
    }
    update();
  }


  clearSearch(){
    _searchAuthorList.clear();
    _searchContinueList.clear();
    _searchBookDataList.clear();
  }

  int _categoryIndex = -1;
  int get categoryIndex => _categoryIndex;

  setCategoryIndex(int index, bool notify){
    _categoryIndex = index;
    if(notify){
      update();
    }
  }


  @override
  hideLoading() {
    DialogHelper.hideLoading();
  }


  @override
  showLoading([String? message]) {
    DialogHelper.showLoading(message);
  }
}
