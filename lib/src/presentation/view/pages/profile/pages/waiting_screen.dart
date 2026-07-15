import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nub_book_sharing/controller/book_controller.dart';
import 'package:nub_book_sharing/src/presentation/view/component/m_appbar.dart';
import 'package:nub_book_sharing/src/presentation/view/component/no_data_screen.dart';
import 'package:nub_book_sharing/src/presentation/view/pages/home/book_details_screen.dart';
import 'package:nub_book_sharing/src/utils/constants/m_colors.dart';
import 'package:nub_book_sharing/src/utils/constants/m_custom_date_converter.dart';
import 'package:nub_book_sharing/src/utils/constants/m_dimensions.dart';
import 'package:nub_book_sharing/src/utils/constants/m_styles.dart';
import 'package:page_transition/page_transition.dart';

class WaitingBookScreen extends StatefulWidget {
  const WaitingBookScreen({super.key});

  @override
  State<WaitingBookScreen> createState() => _DownloadBookScreenState();
}

class _DownloadBookScreenState extends State<WaitingBookScreen> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<BookController>(
      builder: (book) => Scaffold(
        backgroundColor: MyColor.getBackgroundColor(),
        appBar: const CustomAppBar(title: 'Waiting for approval',),
        body: SafeArea(
          child: Column(
            children: [

              if(book.isPendingBookEmpty)...[
                const Expanded(child: Center(child: CircularProgressIndicator())),
              ]else if(book.pendingBookDataList.isEmpty)...[
                const Expanded(child: NoDataScreen()),
              ]else...[
                Expanded(
                  child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: book.pendingBookDataList.length,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      itemBuilder: (_, index){
                        return InkWell(
                          onTap: ()=>   Navigator.push(context, PageTransition(child: BookDetailsScreen(bookModel: book.pendingBookDataList[index], isPending: true, index: index,), type: PageTransitionType.fade)),
                            child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                                color: MyColor.getCardColor(),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: MyColor.getGreyColor().withOpacity(0.1),
                                    spreadRadius: 0.5,
                                    blurRadius: 0.5,
                                    offset: const Offset(2, 2),
                                  ), BoxShadow(
                                    color: MyColor.getGreyColor().withOpacity(0.1),
                                    spreadRadius: 0.5,
                                    blurRadius: 0.5,
                                    offset: const Offset(-1, -1),
                                  )
                                ]
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(book.pendingBookDataList[index].title ?? '', style: robotoRegular.copyWith(color: MyColor.getTextColor(), fontSize: MySizes.fontSizeLarge),),
                                Row(
                                  children: [
                                    Text(book.pendingBookDataList[index].authorName ?? '', style: robotoLight.copyWith(color: MyColor.getTextColor(), fontSize: MySizes.fontSizeDefault),),
                                    Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 8),
                                      height: 10,
                                      width: 2,
                                      color: MyColor.getTextColor(),
                                    ),
                                    Text(MyDateConverter.dayMonthYearConvert(book.pendingBookDataList[index].createAt ?? ''), style: robotoLight.copyWith(color: MyColor.getTextColor(), fontSize: MySizes.fontSizeDefault),),

                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
