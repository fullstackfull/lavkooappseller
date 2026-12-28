/// What the reader of the design register has to know of this app: where its kit lies, how it opens things, and what its old
/// look wore. The shopping app has a file of the same shape.
abstract final class ThisApp {
  static const String name = 'the management app';

  /// The parts new pages are built from. They are the new look and have no rows, except what they open themselves.
  static final RegExp kit = RegExp(r'^lib/(common/basewidgets/lavkoo|theme)/');

  /// Parts of the app that many pages share. They belong to none of them.
  static final RegExp shared = RegExp(r'^lib/(common|helper|main\.dart)');

  static final RegExp drawsNothing = RegExp(
      r'/(controllers|domain|data|models|enums|enum|utill|localization|services)/|^lib/(helper|utill|di_container|notification)|_texts\.dart$');

  /// The folders whose public widgets are pages.
  static final RegExp pages = RegExp(r'^lib/features/.*/screens?/');

  static const Set<String> frames = {
    'SplashScreen',
    'DashboardScreen',
    'LavkooNavBarWidget',
    'MaintenanceScreen',
    'UpdateScreen',
    'NoDataScreen',
    'PlatformAdminShellScreen',
    'PlatformAdminHomeScreen',
    'PlatformInsidePage',
  };

  /// What a page is built in that takes the place of another one without being opened by a route.
  static const Set<String> pageShells = {'PlatformInsidePage'};

  static const Map<String, String> shows = {
    'showLavkooSheet': 'sheet',
    'showModalBottomSheet': 'sheet',
    'showCupertinoModalPopup': 'sheet',
    'showMenu': 'sheet',
    'showDialog': 'dialog',
    'showGeneralDialog': 'dialog',
    'showDatePicker': 'dialog',
    'showTimePicker': 'dialog',
    'MaterialPageRoute': 'page',
    'CupertinoPageRoute': 'page',
    'PageRouteBuilder': 'page',
  };

  /// Drawn by Flutter itself; the row is the call.
  static const Set<String> ofThePhone = {
    'showMenu',
    'showDatePicker',
    'showTimePicker',
  };

  static const String? drawsSections = null;
  static const String? router = null;

  static String familyOf(String folder) => folder;

  static final Map<String, RegExp> holds = {
    'fields': RegExp(
        r'\b(?:CustomTextFieldWidget|TextField|TextFormField|CustomSearchFieldWidget|LavkooFieldWidget|LavkooListFieldWidget|LavkooTapFieldWidget|DiscountTextFieldWidget|TypeAheadField|PinCodeTextField)\('),
    'lists': RegExp(
        r'\b(?:ListView|GridView|SliverList|SliverGrid|LazyPaginatedListView|PaginatedListViewWidget)\b'),
    'charts': RegExp(
        r'\b(?:SfCartesianChart|SfCircularChart|LineChart|BarChart|PieChart|LavkooDayBarsWidget|LavkooRingWidget|LavkooSharesWidget|LavkooSkylineWidget|LavkooHeatWidget|LavkooChartListWidget|LavkooSplitBarWidget|LavkooSparkWidget)\('),
  };

  /// What the old look wore and the new one does not. Found by reading the pages that were composed anew beside those that
  /// were not. What the new kit itself uses is no mark.
  static final Map<String, RegExp> marks = {
    'old letters': RegExp(r'\b(?:titillium\w+|roboto[A-Z]\w+)\b'),
    'old sizes': RegExp(r'\bDimensions\.fontSize\w+'),
    'colours of the old theme': RegExp(
        r'\bTheme\.of\(\w+\)\s*\.(?:primaryColor|cardColor|hintColor|highlightColor|disabledColor|dividerColor|'
        r'canvasColor|scaffoldBackgroundColor|colorScheme|textTheme)\w*|\bColorResources\.\w+|\bColorHelper\.\w+'),
    'colours by hand':
        RegExp(r'\bColors\.(?!transparent|white\b|black\b|of\b)\w+'),
    'picture files': RegExp(
        r'\b(?:Image\.asset|CustomAssetImageWidget|CustomBottomSheetWidget|Lottie\.\w+|SvgPicture\.asset)\('),
    'plain waiting': RegExp(
        r'\b(?:CircularProgressIndicator|LinearProgressIndicator|CustomLoaderWidget|SpinKit\w+|Shimmer\.\w+)\('),
    'plain dialogs': RegExp(r'\b(?:Alert|Simple)?Dialog\('),
    'plain controls': RegExp(
        r'\b(?:Checkbox|CheckboxListTile|Switch|FlutterSwitch|Radio|RadioListTile|PopupMenuButton|DropdownButton\w*|'
        r'ElevatedButton|Slider|ListTile|ExpansionTile|AppBar|TabBar|ChoiceChip|FilterChip|ActionChip|SfDateRangePicker|'
        r'show(?:Date|Time)Picker)(?:<\w+>)?\('),
    'old shadows': RegExp(r'\bThemeShadow\.'),
  };
}
