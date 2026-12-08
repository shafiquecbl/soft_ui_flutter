import 'package:soft_ui_flutter/material.dart';

import '../sample_value.dart';
import '../widget_sample.dart';

part 'navigation/destinations.dart';
part 'navigation/app_bars.dart';
part 'navigation/surfaces.dart';
part 'navigation/collections.dart';
part 'navigation/scroll_feed.dart';
part 'navigation/paginated_table.dart';

const _places = ['Library', 'Saved', 'Recent'];
const _icons = [
  Icons.menu_book_outlined,
  Icons.bookmark_outline,
  Icons.history,
];
const _topics = [
  'Field notes',
  'Sketches',
  'Reading list',
  'Maps',
  'Journal',
  'Ideas',
];

final Map<String, List<WidgetSample>> navigationGroups = {
  'Navigation': [
    WidgetSample(
      'TabBar · Tab · TabBarView · TabPageSelector · TabPageSelectorIndicator',
      _tabs(secondary: false),
    ),
    WidgetSample('TabBar.secondary', _tabs(secondary: true)),
    WidgetSample('NavigationBar · NavigationDestination', _navigationBar()),
    for (final behavior in NavigationDestinationLabelBehavior.values)
      WidgetSample(
        'NavigationDestinationLabelBehavior.${behavior.name}',
        _navigationBar(behavior: behavior),
      ),
    WidgetSample(
      'BottomNavigationBar · BottomNavigationBarItem',
      _bottomNavigation(null),
    ),
    WidgetSample(
      'BottomNavigationBarType.fixed',
      _bottomNavigation(BottomNavigationBarType.fixed),
    ),
    WidgetSample(
      'BottomNavigationBarType.shifting',
      _bottomNavigation(BottomNavigationBarType.shifting),
    ),
    WidgetSample('NavigationRail · NavigationRailDestination', _rail()),
    WidgetSample('NavigationRail extended', _rail(extended: true)),
    for (final labels in NavigationRailLabelType.values)
      WidgetSample(
        'NavigationRailLabelType.${labels.name}',
        _rail(labels: labels),
      ),
    WidgetSample('NavigationIndicator', _indicator()),
    WidgetSample(
      'AppBar · Scaffold · Drawer · DrawerHeader · DrawerButton · EndDrawerButton',
      _drawers(),
    ),
    WidgetSample(
      'NavigationDrawer · NavigationDrawerDestination · UserAccountsDrawerHeader',
      _navigationDrawer(),
    ),
    WidgetSample('BottomAppBar · FloatingActionButton', _bottomAppBar()),
    for (final (label, bar) in [
      (
        'SliverAppBar · FlexibleSpaceBar',
        const SliverAppBar(
          primary: false,
          pinned: true,
          expandedHeight: 128,
          flexibleSpace: FlexibleSpaceBar(title: Text('Field notes')),
        ),
      ),
      (
        'SliverAppBar.medium',
        const SliverAppBar.medium(primary: false, title: Text('Field notes')),
      ),
      (
        'SliverAppBar.large',
        const SliverAppBar.large(primary: false, title: Text('Field notes')),
      ),
    ])
      WidgetSample(label, _sliver(bar)),
    const WidgetSample(
      'BackButtonIcon · CloseButtonIcon · DrawerButtonIcon · EndDrawerButtonIcon',
      Wrap(
        spacing: 16,
        children: [
          BackButtonIcon(),
          CloseButtonIcon(),
          DrawerButtonIcon(),
          EndDrawerButtonIcon(),
        ],
      ),
    ),
    WidgetSample('BackButton · CloseButton', Builder(builder: _routeButtons)),
    WidgetSample('AnimatedIcon · ExpandIcon', _animatedIcons()),
  ],
  'Surfaces': [
    const WidgetSample(
      'Card',
      Card(child: ListTile(title: Text('Field notes'))),
    ),
    const WidgetSample(
      'Card.filled',
      Card.filled(child: ListTile(title: Text('Field notes'))),
    ),
    const WidgetSample(
      'Card.outlined',
      Card.outlined(child: ListTile(title: Text('Field notes'))),
    ),
    WidgetSample('ListTile', _listTile()),
    const WidgetSample(
      'ExpansionTile',
      ExpansionTile(
        title: Text('Notebook'),
        children: [
          ListTile(title: Text('Field notes')),
          ListTile(title: Text('Sketches')),
        ],
      ),
    ),
    WidgetSample('ExpansionPanelList · ExpansionPanel', _panels()),
    WidgetSample(
      'ExpansionPanelList.radio · ExpansionPanelRadio',
      _radioPanels(),
    ),
    const WidgetSample(
      'GridTile · GridTileBar',
      SizedBox(
        height: 144,
        child: GridTile(
          footer: GridTileBar(title: Text('Highlands')),
          child: Image(
            image: AssetImage('assets/highlands.jpg'),
            fit: BoxFit.cover,
          ),
        ),
      ),
    ),
    const WidgetSample('Divider', Divider()),
    const WidgetSample(
      'VerticalDivider',
      SizedBox(
        height: 48,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Library'),
            SizedBox(width: 12),
            VerticalDivider(),
            SizedBox(width: 12),
            Text('Saved'),
          ],
        ),
      ),
    ),
    const WidgetSample('Scrollbar · RefreshIndicator', _ScrollFeed()),
    WidgetSample('CarouselView', _carousel(weighted: false)),
    WidgetSample('CarouselView.weighted', _carousel(weighted: true)),
    WidgetSample('ReorderableListView', _reorderable()),
    WidgetSample('DataTable · DataColumn · DataRow · DataCell', _dataTable()),
    const WidgetSample('PaginatedDataTable', _PaginatedTable()),
    WidgetSample('Material · Ink · InkWell', _ink(response: false)),
    WidgetSample('InkResponse', _ink(response: true)),
    WidgetSample('TableRowInkWell', _rowInk()),
    WidgetSample(
      'MergeableMaterial · MaterialSlice · MaterialGap',
      _mergeable(),
    ),
  ],
};
