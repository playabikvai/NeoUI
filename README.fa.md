<p align="center"><strong>به نام خدا</strong></p>

<p align="center"><img src="images/NeoUI-Banner.webp" width="460" alt="بنر پروژهٔ NeoUI"></p>
<h1 align="center">NeoUI</h1>
<p align="center" dir="rtl"><strong>جلوه‌های شیشه‌ای سازگار با دستگاه و کنترل‌های دسترس‌پذیر برای موبایل، وب و دسکتاپ</strong></p>
<p align="center"><a href="README.md">English</a> · فارسی · <a href="LICENSE">MIT</a></p>

<div dir="rtl" lang="fa">

**آغاز پروژه در دسامبر ۲۰۲۶** — پژوهش و طراحی را شروع کرده‌ایم. این مخزن برنامهٔ پیشنهادی ساخت نسخهٔ نخست را توضیح می‌دهد. هنوز بسته‌ای برای نصب یا نمونه‌ای برای اجرا منتشر نشده است.

## چه می‌سازیم؟

هدف پروژهٔ متن‌باز NeoUI این است که کتابخانه‌های موجود رابط کاربری را در یک سیستم طراحی مشترک به کار بگیرد. توسعه‌دهنده می‌تواند رنگ، فاصله، حرکت و کنتراست را برای چند پلتفرم هماهنگ کند و در هر محیط، شیوهٔ آشنای کار با کنترل‌ها را حفظ کند.

برای نمونه، نوار پیمایشی را تصور کنید که تصویر زیر آن با حرکت صفحه جابه‌جا می‌شود. در دستگاه‌های توانمند، سطح شیشه‌ای نوار می‌تواند تصویر را بشکند. در دستگاه‌های دیگر، محو کردن پس‌زمینه کافی است. اگر کاربر کاهش شفافیت را انتخاب کند، نوار باید کاملاً مات شود. در هر سه حالت، برچسب‌ها، ترتیب فوکوس و عملکرد دکمه‌ها باید یکسان بمانند.

## اجزای برنامه‌ریزی‌شده

نام‌ها پیشنهادی‌اند. پشتیبانی هر پلتفرم را پس از آزمون اعلام می‌کنیم.

### ناوبری و چیدمان

<p align="center">
  <img src="assests/gifs/navigationlayouts.gif" width="640" alt="پیمایش بین زبانه‌ها">
</p>

<p dir="ltr"><code>NeoTabBar</code> · <code>NeoTabBarNative</code> · <code>NeoSidebar</code> · <code>NeoTabRail</code> · <code>NeoTabScaffold</code> · <code>NeoToolbar</code> · <code>NeoPageControl</code></p>

### دکمه‌ها و کنترل‌ها

<p align="center">
  <img src="assests/gifs/buttonscontrols.gif" width="320" alt="کنترل روشنایی">
  <img src="assests/gifs/switch.gif" width="360" alt="کلید روشن و خاموش">
</p>

<p dir="ltr"><code>NeoButton</code> · <code>NeoButton.icon</code> · <code>NeoGlassButtonGroup</code> · <code>NeoSlider</code> · <code>NeoSliderController</code> · <code>NeoSwitch</code> · <code>NeoSwitchController</code> · <code>NeoSegmentedControl</code> · <code>NeoStepper</code> · <code>NeoColorWell</code> · <code>NeoPopUpButton</code> · <code>NeoIcon</code></p>

### منوها و تعامل‌ها

<p align="center">
  <img src="assests/gifs/menus.gif" width="195" alt="منوی زمینه">
  <img src="assests/gifs/alerts.gif" width="245" alt="هشدار خروج">
  <img src="assests/gifs/interactions.gif" width="235" alt="تنظیم نوردهی">
</p>

<p dir="ltr"><code>NeoPopupMenuButton</code> · <code>NeoPopupMenuButton.icon</code> · <code>NeoActionSheet</code> · <code>NeoAlert</code> · <code>NeoContextMenu</code> · <code>NeoPopover</code> · <code>NeoToast</code></p>

### سطوح شیشه‌ای و پنل‌ها

<p align="center">
  <img src="assests/gifs/glass.gif" width="330" alt="نوار شیشه‌ای روی نقشه">
</p>

<p dir="ltr"><code>NeoLiquidGlassContainer</code> · <code>NeoGlassCard</code> · <code>NeoFloatingIsland</code> · <code>NeoBottomSheet</code> · <code>NeoNativeSheet</code></p>

### جست‌وجو و نشانگرها

<!-- ![جست‌وجو و نشانگرها](assests/gifs/search.gif) -->

<p dir="ltr"><code>NeoSearchBar</code> · <code>NeoSearchBarController</code> · <code>NeoProgressIndicator</code> · <code>NeoGauge</code> · <code>NeoDatePicker</code> · <code>NeoScrollEdgeEffect</code></p>

### یکپارچگی با سیستم و دسترس‌پذیری

<p align="center">
  <img src="assests/gifs/system.gif" width="390" alt="معرفی اعلان‌ها">
</p>

<p dir="ltr"><code>NeoTabBarRouteObserver</code> · <code>NeoAccessibility</code></p>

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
| اندروید با Kotlin و Java | کنترل‌های Compose و سازگاری با Android Views |
| وب با JavaScript و TypeScript | سبک‌های پایه با CSS و استفادهٔ اختیاری از Web Components برای جلوه‌های پیشرفته |
| ری‌اکت نیتیو با JavaScript و TypeScript | کنترل‌های بومی همراه با کتابخانه‌های اختیاری محوشدگی و انیمیشن |
| دسکتاپ با ‎C#‎ و ‎C++‎ | ارزیابی جداگانهٔ Avalonia و Qt Quick |

توسعهٔ اپلیکیشن برای iOS خارج از محدودهٔ فعلی پروژه است.

## پژوهش و مشارکت

برای رندر روی اندروید، [Adaptive Liquid Glass](https://pub.dev/packages/adaptive_liquid_glass) را بررسی می‌کنیم. برای طراحی رفتار جایگزین کنترل‌ها از [Cupertino Native Better](https://pub.dev/packages/cupertino_native_better) و برای جلوه‌های وب از [LiquidGlass.dev](https://liquidglass.dev/) ایده می‌گیریم. انتخاب هر کتابخانه به نتیجهٔ بررسی کارایی، دسترس‌پذیری، سازگاری و مجوز آن بستگی دارد.

برای پیشنهاد یک کنترل یا کتابخانه، [موضوع تازه‌ای در گیت‌هاب ثبت کنید](https://github.com/playabikvai/NeoUI/issues). می‌توانید فارسی یا انگلیسی بنویسید. پلتفرم هدف، یک نمونه از تعامل کاربر و رفتار مورد انتظار هنگام غیرفعال بودن جلوه‌های بصری را توضیح دهید.

پروژهٔ NeoUI مستقل است. کد اصلی پروژه تحت [مجوز MIT](LICENSE) منتشر می‌شود. مجوزها و اعلان‌های حقوقی آثار دیگران به قوت خود باقی می‌مانند.

</div>
