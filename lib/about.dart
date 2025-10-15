import 'package:flutter/material.dart';

class About extends StatelessWidget {
  const About({super.key});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.deepPurple,
          title: const Text("About Page"),
        ),
        body: Column(
          children: [
            const TabBar(
              tabs: [
                Center(
                  child: Tab(
                    child: Icon(
                      Icons.settings_outlined,
                      color: Colors.blue,
                    ),
                  ),
                ),
                Center(
                  child: Tab(
                    child: Icon(
                      Icons.home_outlined,
                      color: Colors.blue,
                    ),
                  ),
                ),
                Center(
                  child: Tab(
                    child: Icon(
                      Icons.favorite_outline,
                      color: Colors.blue,
                    ),
                  ),
                ),
                Center(
                  child: Tab(
                    child: Icon(
                      Icons.favorite_outline,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: TabBarView(children: [
                Container(
                  color: const Color.fromARGB(255, 173, 33, 33),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [Center(child: Text("Tab 1"))],
                  ),
                ),
                Container(
                  color: Colors.white,
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [Center(child: Text("Tab 2"))],
                  ),
                ),
                Container(
                  color: const Color.fromARGB(255, 122, 83, 83),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [Center(child: Text("Tab 3"))],
                  ),
                ),
                Container(
                  color: Colors.grey,
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [Center(child: Text("Tab 4"))],
                  ),
                ),
              ]),
            )
          ],
        ),
      ),
    );
  }
}
