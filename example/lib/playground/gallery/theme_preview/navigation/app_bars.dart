part of '../navigation.dart';

Widget _drawers() => SampleValue<String>(
  _places.first,
  (context, label, select) => SizedBox(
    height: 288,
    child: MediaQuery.removePadding(
      context: context,
      removeTop: true,
      removeBottom: true,
      child: Scaffold(
        primary: false,
        appBar: AppBar(
          primary: false,
          leading: const DrawerButton(),
          title: const Text('Library'),
          actions: const [EndDrawerButton()],
        ),
        drawer: Drawer(
          child: Builder(
            builder: (drawerContext) => ListView(
              primary: false,
              children: [
                const DrawerHeader(child: Text('Collections')),
                for (final place in _places)
                  ListTile(
                    title: Text(place),
                    onTap: () {
                      select(place);
                      Scaffold.of(drawerContext).closeDrawer();
                    },
                  ),
              ],
            ),
          ),
        ),
        endDrawer: Drawer(
          child: Builder(
            builder: (drawerContext) => ListView(
              primary: false,
              children: [
                const DrawerHeader(child: Text('Notebooks')),
                for (final topic in _topics.take(2))
                  ListTile(
                    title: Text(topic),
                    onTap: () {
                      select(topic);
                      Scaffold.of(drawerContext).closeEndDrawer();
                    },
                  ),
              ],
            ),
          ),
        ),
        body: Center(child: Text(label)),
      ),
    ),
  ),
);

Widget _navigationDrawer() => SampleValue<int>(
  0,
  (context, index, select) => SizedBox(
    height: 344,
    child: MediaQuery.removePadding(
      context: context,
      removeTop: true,
      removeBottom: true,
      child: NavigationDrawer(
        selectedIndex: index,
        onDestinationSelected: select,
        children: [
          const UserAccountsDrawerHeader(
            currentAccountPicture: CircleAvatar(child: Text('SK')),
            accountName: Text('Sam Khan'),
            accountEmail: Text('sam@example.com'),
          ),
          for (var i = 0; i < _places.length; i++)
            NavigationDrawerDestination(
              icon: Icon(_icons[i]),
              label: Text(_places[i]),
            ),
        ],
      ),
    ),
  ),
);

Widget _sliver(SliverAppBar bar) => SizedBox(
  height: 252,
  child: Material(
    type: MaterialType.transparency,
    clipBehavior: Clip.hardEdge,
    child: CustomScrollView(
      primary: false,
      slivers: [
        bar,
        SliverList.list(
          children: [for (final topic in _topics) ListTile(title: Text(topic))],
        ),
      ],
    ),
  ),
);

Widget _bottomAppBar() => SampleValue<int>(
  0,
  (context, count, change) => SizedBox(
    height: 208,
    child: Scaffold(
      primary: false,
      body: Center(child: Text('Notes: $count')),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'Add note',
        onPressed: () => change(count + 1),
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      bottomNavigationBar: BottomAppBar(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: IconButton(
            tooltip: 'Remove note',
            onPressed: count == 0 ? null : () => change(count - 1),
            icon: const Icon(Icons.remove),
          ),
        ),
      ),
    ),
  ),
);

Widget _routeButtons(BuildContext context) => Align(
  alignment: AlignmentDirectional.centerStart,
  child: OutlinedButton(
    onPressed: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(
            leading: const BackButton(),
            title: const Text('Field notes'),
            actions: const [CloseButton()],
          ),
          body: const Center(child: Text('Notebook details')),
        ),
      ),
    ),
    child: const Text('Open notebook'),
  ),
);
