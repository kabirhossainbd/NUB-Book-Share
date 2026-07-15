import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nub_book_sharing/controller/book_controller.dart';
import 'package:nub_book_sharing/controller/home_controller.dart';
import 'package:nub_book_sharing/src/presentation/view/component/book_widget.dart';
import 'package:nub_book_sharing/src/presentation/view/component/custom_image.dart';
import 'package:nub_book_sharing/src/presentation/view/component/no_data_screen.dart';
import 'package:nub_book_sharing/src/presentation/view/pages/author/author_profile_screen.dart';
import 'package:nub_book_sharing/src/presentation/view/pages/author/author_screen.dart';
import 'package:nub_book_sharing/src/presentation/view/pages/my_book/my_book_screen.dart';
import 'package:nub_book_sharing/src/utils/constants/m_colors.dart';
import 'package:nub_book_sharing/src/utils/constants/m_dimensions.dart';
import 'package:nub_book_sharing/src/utils/constants/m_styles.dart';
import 'package:page_transition/page_transition.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchCon  = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void initState() {
    Get.find<BookController>().clearSearch();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (home) => GetBuilder<BookController>(
        builder: (search) => Scaffold(
          backgroundColor: MyColor.getBackgroundColor(),
          appBar: AppBar(
            backgroundColor: MyColor.getBackgroundColor(),
            leadingWidth: 0,
            leading: const SizedBox(),
            title: Row(
              children: [
                IconButton(
                  onPressed: Get.back,
                  icon: Icon(Icons.arrow_back_ios, color: MyColor.getTextColor(), size: 26,),
                ),
                Expanded(
                  child: Container(
                    height: 48,
                    alignment: Alignment.center,
                   // padding: const EdgeInsets.only(left: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: MyColor.getBorderColor()),
                    ),
                    child: TextField(
                      controller: _searchCon,
                      focusNode: _searchFocus,
                      style: robotoRegular.copyWith(fontSize: MySizes.fontSizeDefault, color: MyColor.getTextColor()),
                      cursorColor: Theme.of(context).primaryColor,
                      autofocus: false,
                      decoration: InputDecoration(
                          fillColor: MyColor.getBackgroundColor(),
                          hintText: 'Search by name',
                          contentPadding: const EdgeInsets.only(left: 12,right: 12,top: 14),
                          border: InputBorder.none,
                          enabledBorder: const OutlineInputBorder(
                            borderRadius: BorderRadius.horizontal(right: Radius.circular(8),left: Radius.circular(8)),
                            borderSide: BorderSide(style: BorderStyle.none, width: 0),
                          ),
                          focusedBorder:  OutlineInputBorder(
                            borderRadius: const BorderRadius.horizontal(right: Radius.circular(8),left: Radius.circular(8)),
                            borderSide: BorderSide(width: 1, color: MyColor.getPrimaryColor()),
                          ),
                          isDense: true,
                          hintStyle: robotoLight.copyWith(fontSize: MySizes.fontSizeLarge, color: MyColor.getGreyColor()),
                          prefixIcon: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Icon(CupertinoIcons.search, size: 24, color: MyColor.colorPrimary,),
                          ),
                          suffixIcon: _searchCon.text.isNotEmpty ? GestureDetector(
                            onTap: (){
                              setState(() {
                                _searchCon.clear();
                                search.clearSearch();
                              });
                            },
                            child: const Padding(
                                padding: EdgeInsets.all(6.0),
                                child: Icon(Icons.cancel)
                            ),
                          ) : const SizedBox()
                      ),
                      onChanged: search.searchAllUsers,
                    ),
                  ),
                ),
              ],
            ),
          ),

          body: ListView(
            children: [
              Column(
                children: [

                  if(_searchCon.text.isNotEmpty && search.searchAuthorList.isNotEmpty)...[
                    _customTitleRow("Publisher", onTap: ()=> Navigator.push(context, PageTransition(child: const AuthorScreen(), type: PageTransitionType.rightToLeft))),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: search.searchAuthorList.length >= 4 ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
                        children: List.generate(search.searchAuthorList.length > 4 ? 4 : search.searchAuthorList.length,(index){
                          return InkWell(
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            hoverColor: Colors.transparent,
                            focusColor: Colors.transparent,
                            onTap: (){
                              Navigator.push(context, PageTransition(child:  AuthorProfileScreen(authorModel: search.searchAuthorList[index],), type: PageTransitionType.rightToLeft));
                            } ,
                            child: Container(
                              alignment: Alignment.center,
                              width: search.searchAuthorList.length >= 4 ? 80 : 100,
                              padding: search.searchAuthorList.length >= 4 ? EdgeInsets.zero : const EdgeInsets.only(left: 8,right: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ClipOval(
                                    child: CustomImageDemo(
                                      url: search.searchAuthorList[index].profile ?? '',
                                      height: 80,
                                      width: 80,
                                      shimmerEnable: false,
                                    ),
                                  ),
                                  const SizedBox(height: 8,),
                                  Text(search.searchAuthorList[index].name ?? "", style: robotoRegular.copyWith(color: MyColor.getTextColor(), fontSize: MySizes.fontSizeDefault), maxLines: 2,overflow: TextOverflow.ellipsis,textAlign: TextAlign.center,)
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ]else if(_searchCon.text.isNotEmpty && search.searchAuthorList.isEmpty)...[
                    _customTitleRow("Publisher", onTap: ()=> Navigator.push(context, PageTransition(child: const AuthorScreen(), type: PageTransitionType.rightToLeft))),
                    const SizedBox(height: 12),
                    const Expanded(child: NoDataScreen())
                  ],
                ],
              ),


              if(search.isContinueBooksEmpty)...[
                const Center(child: CircularProgressIndicator()),
              ]else if(search.searchContinueList.isEmpty)...[

              ]else...[
                _customTitleRow("Continue reading", onTap: (){
                  Navigator.push(context, PageTransition(child: const MyBookScreen(selectedIndex: 0, isShowAppbar: true,), type: PageTransitionType.rightToLeft));
                 // home.setPage(1);
                  home.setSelectedIndex(0, true);
                }),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Padding(
                      padding: const EdgeInsets.only(left: 8.0, right: 8),
                      child: Row(
                        children: List.generate(search.searchContinueList.length > 5 ? 5 : search.searchContinueList.length,(index){
                          return  Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: BookWidget(bookModel: search.searchContinueList[index], isReading: true,),
                          );
                        }),
                      )
                  ),
                ),
              ],


              if(search.isBookEmpty)...[
                const Center(child: CircularProgressIndicator()),
              ]else if(search.searchBookDataList.isEmpty)...[

              ]else...[
                _customTitleRow("Trending books", onTap: (){
                  Navigator.push(context, PageTransition(child: const MyBookScreen(selectedIndex: 1, isShowAppbar: true,), type: PageTransitionType.rightToLeft));
                  home.setSelectedIndex(1, true);
                }),
                const SizedBox(height: 12),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Padding(
                      padding: const EdgeInsets.only(left: 8.0, right: 8),
                      child: Row(
                        children: List.generate(search.searchBookDataList.length > 5 ? 5 : search.searchBookDataList.length,(index){
                          return  Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: BookWidget(bookModel: search.searchBookDataList[index], isReading: false,),
                          );
                        }),
                      )
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  _customTitleRow(String title, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16,16,16,0),
      child: Row( crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: Text(title, style: robotoBold.copyWith(color: MyColor.getTextColor(), fontSize: MySizes.fontSizeExtraLarge ),)),
          GestureDetector(
            onTap: onTap,
            child: Text("See more", style: robotoBold.copyWith(color: MyColor.getPrimaryColor(), fontSize: MySizes.fontSizeDefault ),),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, color: MyColor.colorPrimary,size: 14,)
        ],
      ),
    );
  }
}
