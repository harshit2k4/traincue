import 'package:flutter/material.dart';

import 'page_body.dart';
import 'page_header.dart';

/// Header above a lazily built list, for long results.
class FilterListPage extends StatelessWidget {
  const FilterListPage({
    super.key,
    required this.title,
    required this.top,
    required this.count,
    required this.itemBuilder,
  });

  final String title;
  final List<Widget> top;
  final int count;
  final Widget Function(BuildContext, int) itemBuilder;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: PageBody(
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: top.length + count + 1,
            itemBuilder: (context, i) {
              if (i == 0) return PageHeader(title: title);
              if (i <= top.length) return top[i - 1];
              return itemBuilder(context, i - top.length - 1);
            },
          ),
        ),
      );
}
