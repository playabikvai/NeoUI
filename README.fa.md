<p align="center"><strong>به نام خدا</strong></p>

<p align="center"><img src="images/NeoUI-Banner.webp" width="460" alt="بنر پروژهٔ NeoUI"></p>
<h1 align="center">NeoUI</h1>
<p align="center" dir="rtl"><strong>جلوه‌های شیشه‌ای سازگار با دستگاه و کنترل‌های دسترس‌پذیر برای موبایل، وب و دسکتاپ</strong></p>
<p align="center"><a href="README.md">English</a> · فارسی · <a href="LICENSE">MIT</a></p>

<div dir="rtl" lang="fa">

**پیش‌نمایش فلاتر برای اندروید** · [راهنمای اجرای نمونهٔ تنظیمات و آزمون‌ها](packages/flutter/neoui/README.md). این نسخه برای توسعهٔ محلی است و هنوز بسته‌ای منتشر نشده است.

## چه می‌سازیم؟

هدف پروژهٔ متن‌باز NeoUI این است که کتابخانه‌های موجود رابط کاربری را در یک سیستم طراحی مشترک به کار بگیرد. توسعه‌دهنده می‌تواند رنگ، فاصله، حرکت و کنتراست را برای چند پلتفرم هماهنگ کند و در هر محیط، شیوهٔ آشنای کار با کنترل‌ها را حفظ کند.

با الهام از **SwiftUI**، می‌خواهیم عمق، شفافیت و حرکت روان طراحی‌های **Liquid Glass** را با هویت بصری مستقل NeoUI بازآفرینی کنیم.

برای نمونه، نوار پیمایشی را تصور کنید که تصویر زیر آن با حرکت صفحه جابه‌جا می‌شود. در دستگاه‌های توانمند، سطح شیشه‌ای نوار می‌تواند تصویر را بشکند. در دستگاه‌های دیگر، محو کردن پس‌زمینه کافی است. اگر کاربر کاهش شفافیت را انتخاب کند، نوار باید کاملاً مات شود. در هر سه حالت، برچسب‌ها، ترتیب فوکوس و عملکرد دکمه‌ها باید یکسان بمانند.

## اجزای برنامه‌ریزی‌شده

نام‌ها پیشنهادی‌اند. پشتیبانی هر پلتفرم را پس از آزمون اعلام می‌کنیم.

### ناوبری و چیدمان

<p align="center">
  <img src="assests/gifs/navigationlayouts.gif" width="640" alt="پیمایش بین زبانه‌ها">
</p>

<p dir="ltr"><code>NeoTabBar</code> · <code>NeoTabBarNative</code> · <code>NeoSidebar</code> · <code>NeoTabRail</code> · <code>NeoTabScaffold</code> · <code>NeoToolbar</code> · <code>NeoNavigationBar</code> · <code>NeoPageControl</code></p>

### دکمه‌ها و کنترل‌ها

<p align="center">
  <img src="assests/gifs/switch.gif" width="360" alt="کلید روشن و خاموش">
  <img src="assests/gifs/buttonscontrols.gif" width="320" alt="کنترل روشنایی">
</p>

<p dir="ltr"><code>NeoButton</code> · <code>NeoButton.icon</code> · <code>NeoGlassButtonGroup</code> · <code>NeoSlider</code> · <code>NeoSliderController</code> · <code>NeoSwitch</code> · <code>NeoSwitchController</code> · <code>NeoSegmentedControl</code> · <code>NeoStepper</code> · <code>NeoColorWell</code> · <code>NeoPopUpButton</code> · <code>NeoIcon</code></p>

### منوها و تعامل‌ها

<p align="center">
  <img src="assests/gifs/menus.gif" width="195" alt="منوی زمینه">
  <img src="assests/gifs/alerts.gif" width="245" alt="هشدار خروج">
</p>

<p dir="ltr"><code>NeoPopupMenuButton</code> · <code>NeoPopupMenuButton.icon</code> · <code>NeoActionSheet</code> · <code>NeoAlert</code> · <code>NeoContextMenu</code> · <code>NeoPopover</code> · <code>NeoToast</code></p>

### سطوح شیشه‌ای و پنل‌ها

<p align="center">
  <img src="assests/gifs/glass.gif" width="330" alt="نوار شیشه‌ای روی نقشه">
</p>

<p dir="ltr"><code>NeoLiquidGlassContainer</code> · <code>NeoGlassCard</code> · <code>NeoFloatingIsland</code> · <code>NeoBottomSheet</code> · <code>NeoNativeSheet</code></p>

### جست‌وجو و نشانگرها

<p align="center">
  <img src="assests/gifs/interactions.gif" width="235" alt="تنظیم نوردهی">
</p>

<p dir="ltr"><code>NeoSearchBar</code> · <code>NeoSearchBarController</code> · <code>NeoProgressIndicator</code> · <code>NeoGauge</code> · <code>NeoDatePicker</code> · <code>NeoScrollEdgeEffect</code></p>

### یکپارچگی با سیستم و دسترس‌پذیری

<p align="center">
  <img src="assests/gifs/system.gif" width="390" alt="معرفی اعلان‌ها">
</p>

<p dir="ltr"><code>NeoTabBarRouteObserver</code> · <code>NeoAccessibility</code></p>

## منوها، برگه‌ها و نوارها (API فلاتر)

این اجزا روی موتور شیشهٔ خود NeoUI ساخته شده‌اند (برگرفته از Liquidum و درون بستهٔ `neoui`، پس برنامه‌ها فقط `package:neoui/neoui.dart` را import می‌کنند): شیشه، چیدمان و فنرهای حرکتی آن که با iOS 26 سنجیده شده‌اند. API عمومی متعلق به خود NeoUI است (مقادیر ساده، enumها و callbackها) تا به پلتفرم‌های دیگر هم منتقل شود. هرجا جزء متن خودش را می‌کشد، فونت و رنگ تأکید از `NeoTheme` گرفته می‌شود.

### NeoMenuItem

یک ردیف از هر منوی NeoUI: `NeoMenuItem(label, icon, onPressed, destructive, checked)`، `NeoMenuItem.divider()` و `NeoMenuItem.submenu(label, icon, items)`. پارامتر `icon` هر ویجتی را می‌پذیرد (`NeoIcon(NeoIcons.copy)` یا `Icon(...)`) و با اندازهٔ ۲۱ و رنگ همان ردیف کشیده می‌شود.

### NeoContextMenu

با فشار طولانی، `child` روی صفحهٔ تیره‌شده بالا می‌آید و منوی شیشه‌ای از دل آن بیرون می‌آید؛ انگشت می‌تواند روی یک ردیف بلغزد و با برداشتن، آن را انتخاب کند. لمس‌های کوتاه مثل قبل به خود ویجت می‌رسند.

```dart
NeoContextMenu(
  items: [
    NeoMenuItem(label: 'Copy', icon: const NeoIcon(NeoIcons.copy), onPressed: copy),
    const NeoMenuItem.divider(),
    NeoMenuItem(label: 'Delete', destructive: true, onPressed: delete),
  ],
  child: photoCard,
)
```

### NeoPopupMenuButton · NeoPopupMenuButton.icon

دکمهٔ شیشه‌ای که کار اصلی‌اش باز کردن منویی است که از خود دکمه شکل می‌گیرد. سبک‌ها: `glass`، `clearGlass` و `prominentGlass`؛ اندازه‌ها از `NeoButtonSize`. برچسب آن به‌صورت زنده از شیشه کشیده می‌شود، پس آیکونش از نوع `IconData` است. `NeoPopUpButton` همچنان انتخابگر مقدار (فهرستی از گزینه‌ها با تیک) باقی می‌ماند.

```dart
NeoPopupMenuButton(label: 'Sort', items: [
  NeoMenuItem(label: 'Name', checked: true, onPressed: byName),
  NeoMenuItem(label: 'Date', onPressed: byDate),
])
```

### NeoPopover

`showNeoPopover` یا `NeoPopover.show(context:, builder:, size:)`: پنلی شیشه‌ای کنار ویجتی که `context` به آن تعلق دارد، با پیکانی رو به آن؛ از پیکان رشد می‌کند، صفحه را تیره نمی‌کند و با لمس بیرون از آن بسته می‌شود. نتیجه، مقداری است که با آن pop شود.

### NeoBottomSheet · NeoNativeSheet

`showNeoBottomSheet` یا `NeoBottomSheet.show(context:, builder:, detents:, showGrabber:, brightness:)`: برگهٔ iOS 26؛ زیر ارتفاع کامل شیشه‌ای و در ارتفاع کامل مات است و بین `NeoSheetDetent.medium`، `.large` و `.height(points)` کشیده می‌شود. `NeoNativeSheet.show(title:, leading:, trailing:, rows:, footer:)` برگه‌ای آماده با چیدمان UIKit است (نوار عنوان با `NeoSheetButton`ها و فهرستی از `NeoSheetRow`ها) و با ردیفی که آن را بسته است تمام می‌شود.

### NeoDatePicker

`NeoDatePicker(value:, onChanged:, mode: NeoDatePickerMode.date | time | dateAndTime, firstDate:, lastDate:)`: انتخابگر فشردهٔ UIKit؛ با لمس، تقویم یا چرخ‌های ساعت روی شیشه‌ای که از برچسب رشد می‌کند باز می‌شود.

### NeoScrollEdgeEffect

لبهٔ نرم iOS 26 جایی که محتوا زیر یک نوار می‌لغزد. آن را در یک `Stack` روی فهرست قرار دهید: `NeoScrollEdgeEffect(edge: NeoScrollEdge.top, controller:, extent:, style: NeoScrollEdgeStyle.soft | dim, backgroundColor:)`. با controller، فقط وقتی محتوا زیر لبه است به‌آرامی ظاهر می‌شود.

### NeoToolbar

صفحه‌ای با نوارهای شیشه‌ای: نوار ناوبری (`title`، `largeTitle`، دکمهٔ بازگشت با `onBack`، `leading` و `actions`) و نوار ابزار پایین با `items` (`NeoBarItem(icon:, label:, onPressed:, menu:, prominent:)` و `NeoBarItem.space()`)؛ محتوا زیر هر دو نوار پیمایش می‌شود.

```dart
NeoToolbar(
  title: 'Notes',
  onBack: () => Navigator.pop(context),
  items: [
    NeoBarItem(icon: Icons.delete_outline, semanticLabel: 'Delete', onPressed: delete),
    const NeoBarItem.space(),
    NeoBarItem(label: 'Done', prominent: true, onPressed: done),
  ],
  child: ListView(children: rows),
)
```

### NeoNavigationBar

نوار ناوبری یک صفحه برای `appBar` در `Scaffold`، مانند UIKit: عنوان (`title`) در وسط، دکمهٔ بازگشت شیشه‌ای (شِورونی که از جهت متن پیروی می‌کند) که وقتی صفحه قابل بازگشت است نشان داده می‌شود (صفحه را می‌بندد یا `onBack` را صدا می‌زند) و `actions` در انتها. رنگ پس‌زمینهٔ صفحه را نگه می‌دارد و هرگز تغییر رنگ نمی‌دهد؛ وقتی محتوا زیرش پیمایش می‌شود خطی نازک به‌آرامی ظاهر می‌شود و ارتفاعش هرگز تغییر نمی‌کند.

```dart
Scaffold(
  appBar: const NeoNavigationBar(title: 'Settings'),
  body: ListView(children: rows),
)
```

## بازخورد، ناوبری تکمیلی و دسترس‌پذیری (API فلاتر)

این اجزا هم به همان شیوه ساخته شده‌اند: شیشهٔ Liquidum (و گروه‌های شیشه‌ای آن که شیشه‌های نزدیک به هم را در هم ذوب می‌کنند) زیر API خود NeoUI. رنگ و فونت از `NeoTheme` می‌آید و همهٔ اجزا از `NeoAccessibility` پیروی می‌کنند (کاهش حرکت، حرکت را کوتاه می‌کند و کاهش شفافیت، شیشه را به سطحی مات تبدیل می‌کند).

### NeoToast

`showNeoToast(context, message:, icon:, actionLabel:, onAction:, duration:)`: کپسولی شیشه‌ای که از بالا لغزان و محوشونده وارد می‌شود، پس از `duration` (۳ ثانیه) خودش می‌رود و با کشیدن به بالا زودتر بسته می‌شود. پیام‌هایی که هنگام نمایش یک پیام نشان داده شوند در صف می‌مانند؛ `NeoToast.dismissAll(context)` همه را پاک می‌کند. صفحه‌خوان‌ها پیام را اعلام می‌کنند. `NeoToast(...)` به‌تنهایی هم یک ویجت است.

```dart
showNeoToast(context, message: 'Photo deleted', actionLabel: 'Undo', onAction: undo);
```

### NeoProgressIndicator

`NeoProgressIndicator(value:)` (خطی، کپسولی ۴ واحدی) و `NeoProgressIndicator.circular(value:, size:)`. با `value` (۰ تا ۱) به‌نرمی به هر مقدار تازه می‌رسد؛ با `null` نامعین است: نوار خطی تکه‌ای را در طول خود می‌چرخاند و نوع دایره‌ای همان چرخندهٔ هشت‌پرهٔ iOS است. جابه‌جایی میان این دو با محوشدن انجام می‌شود. در هر فریم فقط نقاشی تغییر می‌کند.

### NeoGauge

سنجه (Gauge) در SwiftUI: `NeoGauge(value:, min:, max:, style: NeoGaugeStyle.linearCapacity | accessoryCircular | accessoryCircularCapacity, label:, currentValueLabel:, minLabel:, maxLabel:, color:, colors:)`. پارامتر `colors` گرادیانی در طول مسیر می‌کشد. مقدار تازه به‌نرمی سر جایش می‌نشیند.

### NeoPageControl

`NeoPageControl(count:, currentPage:, onPageChanged:, controller:, glass:)`: نقطه‌های صفحه در iOS. نقطهٔ فعلی به‌سوی صفحهٔ بعد کشیده می‌شود و صفحهٔ قبلی را رها می‌کند؛ لمس پیش یا پس از آن یک صفحه عقب یا جلو می‌برد و کشیدن روی نقطه‌ها میان صفحه‌ها جابه‌جا می‌شود. با یک `PageController` موقعیت پیمایش را میان صفحه‌ها هم دنبال می‌کند. `glass: true` نقطه‌ها را روی کپسولی شیشه‌ای می‌گذارد.

### NeoFloatingIsland

`NeoFloatingIsland(expanded:, onExpandedChanged:, child:, expandedChild:, accessory:, onAccessoryTap:)`: قرصی شیشه‌ای (پخش‌کنندهٔ کوچک یا وضعیت زنده) که با فنر به پنلی گرد باز و دوباره بسته می‌شود و دو محتوا درون شیشه جای خود را با محوشدن به هم می‌دهند. `accessory` اختیاری در دایرهٔ شیشه‌ای خودش کنار قرص می‌نشیند و هنگام باز شدن در پنل ذوب می‌شود. اندازه‌ها: `collapsedWidth`، `collapsedHeight`، `expandedWidth`، `expandedHeight` و `expandedRadius`.

### NeoSidebar · NeoTabRail

ناوبری شیشه‌ای برای صفحه‌های پهن که همان `NeoTabItem`های `NeoTabBar` را می‌گیرد. `NeoSidebar(title:, items:, selectedIndex:, onSelected:, header:, footer:, width:)` نوار کناری شناور iPadOS 26 است و `NeoTabRail(items:, selectedIndex:, onSelected:, showLabels:, leading:, trailing:)` کپسولی عمودی از زبانه‌ها. در هر دو، برجستگی انتخاب به ردیف تازه می‌لغزد و ردیف‌ها برای صفحه‌خوان و صفحه‌کلید دکمه‌اند. خودتان آن‌ها را کنار محتوا بگذارید؛ `NeoTabScaffold` نوار پایینش را نگه می‌دارد.

### NeoTabBarNative

`NeoTabBarNative(items:, selectedIndex:, onSelected:, selectedColor:)`: در iOS و macOS نوار زبانهٔ خود سیستم (`UITabBar` در UIKit، از راه cupertino_native_better؛ ۲ تا ۵ زبانه، برچسب‌ها با فونت `NeoTheme`) و در جاهای دیگر `NeoTabBar`. `NeoTabBarNative.isNative` می‌گوید کدام است و `forceFallback: true` همیشه `NeoTabBar` را می‌کشد.

### NeoTabBarRouteObserver

آن را به `observers` یک ناوبر بدهید و به `NeoTabBar(routeObserver:)` (یا `NeoTabBarNative`) بسپارید: نواری که بالای آن ناوبر قرار دارد، وقتی صفحه‌ای روی صفحهٔ نخست باز می‌شود (`hideOnPush`) یا دیالوگ یا برگه‌ای باز است (`hideOnModal`)، به پایین می‌لغزد و کنار می‌رود و با بسته شدن آن‌ها برمی‌گردد. در iOS و macOS به نوار بومی هم گزارش می‌دهد.

```dart
final tabRoutes = NeoTabBarRouteObserver();
MaterialApp(navigatorObservers: [tabRoutes], /* ... */);
NeoTabBar(items: tabs, selectedIndex: i, onSelected: select, routeObserver: tabRoutes);
```

### NeoAccessibility

`NeoAccessibility(reduceMotion:, reduceTransparency:, boldText:, highContrast:, textScale:, child:)`: تنظیمات برای همهٔ اجزای زیر آن؛ هرچه null بماند از سیستم پیروی می‌کند. این تنظیمات در `MediaQuery` نوشته می‌شوند (تا ویجت‌های خود فلاتر هم پیروی کنند) و کاهش شفافیت، شیشهٔ `NeoTheme` را خاموش می‌کند. `NeoAccessibility.of(context)` آن‌ها را می‌خواند (`reduceMotion`، `reduceTransparency`، `boldText`، `highContrast`، `textScaler` و `motion(duration)`).

منوها، انتخابگر تاریخ و نوارهای `NeoToolbar` هم اکنون برچسب‌هایشان را با فونت `NeoTheme` می‌کشند.

پیش‌فرض‌ها درون خود بسته‌اند: `NeoButton`، `NeoSwitch`، `NeoSlider`، `NeoSegmentedControl`، `NeoStepper`، `NeoTabBar` و بقیه بدون هیچ سبک‌دهی همان ظاهر و حرکتِ گالری را دارند. `NeoTheme.appTheme(brightness, fonts:, colors:)` تم برنامه‌ای را می‌دهد که این اجزا بر پایهٔ آن طراحی شده‌اند (آبی سیستمی iOS، پس‌زمینهٔ گروهی و سطوح)؛ رنگ تأکید به‌طور پیش‌فرض آبی سیستمی iOS است (`NeoColors.accentFor`)، دکمه‌ها و کنترل‌های قطعه‌ای با فونت `NeoTheme` کشیده می‌شوند، کلیدها، اسلایدرها و کنترل‌های قطعه‌ای هنگام روشن یا خاموش شدن شیشه به نرمی جابه‌جا می‌شوند و یک `NeoTheme` تودرتو تنظیم شیشهٔ بیرونی را نگه می‌دارد مگر آنکه `glassEnabled` را خودش تعیین کند. همه‌چیز در سطح تم یا تک‌تک ویجت‌ها قابل تغییر است.

روشن یا تیره بودن از برنامه پیروی می‌کند، نه فقط از گوشی: زیر بیرونی‌ترین `NeoTheme`، شیشه، منوها، هشدارها، برگه‌ها و انتخابگرها روشنایی خود را از `Theme` برنامه (`MaterialApp.theme`/`darkTheme`/`themeMode`) می‌گیرند؛ پس برنامه‌ای که روی گوشیِ روشن، تیره نمایش داده شود شیشهٔ تیره می‌گیرد و برعکس. تغییر آن فقط بازسازی می‌کند؛ برنامه از نو ساخته نمی‌شود و پشتهٔ پیمایش خود را نگه می‌دارد.

در اندروید، `NeoSwitch`، `NeoSlider` و `NeoSegmentedControl` همیشه کنترل‌های خود NeoUI هستند و بسته به `NeoTheme.glassEnabled` با شیشه یا بدون آن کشیده می‌شوند؛ کنترل‌های سیستمی (از راه cupertino_native_better) فقط در iOS و macOS و وقتی شیشه خاموش است به کار می‌روند.

## پیشنهاد برای نخستین مرحلهٔ ساخت

پیشنهاد می‌کنیم با یک گالری کوچک فلاتر روی اندروید شروع کنیم تا بتوان رفتار کنترل‌ها را در حالت‌های مختلف نمایش، روی یک صفحه مقایسه کرد.

۱. **تعریف پوسته** — رنگ‌های روشن و تیره، فاصله‌ها، شعاع گوشه‌ها و تنظیمات حرکت را به‌صورت مقادیر مشترک طراحی تعریف کنیم.

۲. **مقایسهٔ سطح‌ها** — روی یک پس‌زمینهٔ متحرک، سه کارت نمایش دهیم. یکی مات، دیگری با پس‌زمینهٔ محو و سومی با جلوهٔ شیشه‌ای مبتنی بر شیدر.

۳. **آزمایش کنترل‌ها** — دکمه، کلید روشن و خاموش و نوار زبانه‌ها را اضافه کنیم. چیدمان فارسی و انگلیسی، متن بزرگ، برچسب‌های صفحه‌خوان و حالت کاهش حرکت را بررسی کنیم.

۴. **انتشار نتایج** — مدل دستگاه، سیستم‌عامل، موتور رندر، زمان رسم هر فریم و مصرف حافظه را برای هر حالت ثبت کنیم. مطمئن شویم بدون پشتیبانی شیدر هم می‌توان از همهٔ کنترل‌ها استفاده کرد.

در معماری پیشنهادی، مقادیر طراحی و قواعد رفتاری مشترک‌اند. هر بستهٔ توسعه این قواعد را با امکانات پلتفرم خودش پیاده می‌کند و از طریق یک لایهٔ واسط به کتابخانه‌های گرافیکی متصل می‌شود.

## نقشهٔ راه پلتفرم‌ها

| پلتفرم و زبان | مسیر پیشنهادی |
| --- | --- |
| فلاتر با Dart | ساخت اولین گالری روی اندروید و مقایسهٔ روش‌های رندر |
| اندروید با Kotlin و Java | کنترل‌های بومی برای کوتلین و جاوا |
| وب با JavaScript و TypeScript | سبک‌های پایه با CSS و استفادهٔ اختیاری از Web Components برای جلوه‌های پیشرفته |
| ری‌اکت نیتیو با JavaScript و TypeScript | کنترل‌های بومی همراه با کتابخانه‌های اختیاری محوشدگی و انیمیشن |
| دسکتاپ با ‎C#‎ و ‎C++‎ | پیمایش با صفحه‌کلید و چیدمان سازگار با اندازهٔ پنجره |

## مشارکت

برای پیشنهاد یک کنترل یا کتابخانه، [موضوع تازه‌ای در گیت‌هاب ثبت کنید](https://github.com/playabikvai/NeoUI/issues). می‌توانید فارسی یا انگلیسی بنویسید. پلتفرم هدف، یک نمونه از تعامل کاربر و رفتار مورد انتظار هنگام غیرفعال بودن جلوه‌های بصری را توضیح دهید.

آیکون‌های <code>NeoIcon</code> از <a href="https://fontawesome.com">Font Awesome Free</a> نسخهٔ ۶٫۷٫۲ ساخت Fonticons, Inc. هستند و تحت مجوز <a href="https://fontawesome.com/license/free">CC BY 4.0</a> منتشر شده‌اند (فقط سبک‌های solid و regular، بدون آیکون برندها؛ متن کامل مجوز در <a href="LICENSES/FontAwesome-Free.txt">LICENSES/FontAwesome-Free.txt</a>).

موتور شیشهٔ NeoUI برگرفته از <a href="https://github.com/mohamedalsamrai/liquidum">Liquidum</a> نسخهٔ ۱٫۱٫۰ ساخت Mohammed AL-Samarraie است و تحت مجوز MIT منتشر شده است (متن کامل مجوز در <a href="LICENSES/Liquidum-MIT.txt">LICENSES/Liquidum-MIT.txt</a>).

پروژهٔ NeoUI مستقل است. کد اصلی پروژه تحت [مجوز MIT](LICENSE) منتشر می‌شود. مجوزها و اعلان‌های حقوقی آثار دیگران به قوت خود باقی می‌مانند.

</div>
