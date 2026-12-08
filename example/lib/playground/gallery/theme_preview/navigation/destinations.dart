part of '../navigation.dart';

Widget _tabs({required bool secondary}) {
  final tabs = [for (final label in _places.take(2)) Tab(text: label)];
  return DefaultTabController(
    length: tabs.length,
    child: Column(
      children: [
        if (secondary) TabBar.secondary(tabs: tabs) else TabBar(tabs: tabs),
        SizedBox(
          height: 80,
          child: TabBarView(
            children: [
              for (final label in _places.take(2))
                Center(child: Text('$label notes')),
            ],
          ),
        ),
        const TabPageSelector(),
      ],
    ),
  );
}

Widget _navigationBar({NavigationDestinationLabelBehavior? behavior}) =>
    SampleValue<int>(
      0,
      (context, index, select) => Column(
        children: [
          Text(_places[index]),
          NavigationBar(
            labelBehavior: behavior,
            selectedIndex: index,
            onDestinationSelected: select,
            destinations: [
              for (var i = 0; i < _places.length; i++)
                NavigationDestination(icon: Icon(_icons[i]), label: _places[i]),
            ],
          ),
        ],
      ),
    );

Widget _bottomNavigation(BottomNavigationBarType? type) => SampleValue<int>(
  0,
  (context, index, select) => Column(
    children: [
      Text(_places[index]),
      BottomNavigationBar(
        type: type,
        currentIndex: index,
        onTap: select,
        items: [
          for (var i = 0; i < _places.length; i++)
            BottomNavigationBarItem(icon: Icon(_icons[i]), label: _places[i]),
        ],
      ),
    ],
  ),
);

Widget _rail({bool extended = false, NavigationRailLabelType? labels}) =>
    SampleValue<int>(
      0,
      (context, index, select) => SizedBox(
        height: 280,
        child: Row(
          children: [
            Flexible(
              child: SingleChildScrollView(
                primary: false,
                scrollDirection: Axis.horizontal,
                child: NavigationRail(
                  extended: extended,
                  labelType: labels,
                  selectedIndex: index,
                  onDestinationSelected: select,
                  destinations: [
                    for (var i = 0; i < _places.length; i++)
                      NavigationRailDestination(
                        icon: Icon(_icons[i]),
                        label: Text(_places[i]),
                      ),
                  ],
                ),
              ),
            ),
            if (!extended) Expanded(child: Center(child: Text(_places[index]))),
          ],
        ),
      ),
    );

Widget _indicator() => SampleValue<bool>(
  true,
  (context, visible, change) => Column(
    children: [
      TweenAnimationBuilder<double>(
        tween: Tween(end: visible ? 1 : 0),
        duration: kThemeAnimationDuration,
        builder: (context, value, _) =>
            NavigationIndicator(animation: AlwaysStoppedAnimation(value)),
      ),
      TextButton(
        onPressed: () => change(!visible),
        child: Text(visible ? 'Hide indicator' : 'Show indicator'),
      ),
    ],
  ),
);

Widget _animatedIcons() => SampleValue<bool>(
  false,
  (context, expanded, change) => Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(end: expanded ? 1 : 0),
            duration: kThemeAnimationDuration,
            builder: (context, value, _) => IconButton(
              tooltip: expanded ? 'Hide details' : 'Show details',
              onPressed: () => change(!expanded),
              icon: AnimatedIcon(
                icon: AnimatedIcons.menu_close,
                progress: AlwaysStoppedAnimation(value),
              ),
            ),
          ),
          ExpandIcon(
            isExpanded: expanded,
            onPressed: (wasExpanded) => change(!wasExpanded),
          ),
        ],
      ),
      if (expanded) const Text('Field notes and sketches'),
    ],
  ),
);
