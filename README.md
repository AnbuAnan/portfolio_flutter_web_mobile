# Developer Portfolio — Flutter Web & Mobile

> My personal portfolio built once in Flutter and shipped to web, Android and iOS — BLoC-driven, responsive, with animated 3D-style sections.

![Flutter](https://img.shields.io/badge/Flutter-Web%20%7C%20Mobile-02569B?logo=flutter&logoColor=white)
![BLoC](https://img.shields.io/badge/flutter__bloc-state-blueviolet)
![go_router](https://img.shields.io/badge/go__router-navigation-blue)
![Status](https://img.shields.io/badge/status-stage%201-orange)

## Sections

- **Hero** — typing-animation headline (`animated_text_kit`) and social links
- **About** — profile, role and background
- **Skills** — skill cards plus an animated skills cube (Flutter, Dart, Firebase, REST APIs, GetX, Provider, Riverpod, Git)
- **Global Reach** — rotating tech globe
- **Featured Projects** — project cards with screenshots (E-Commerce, Chat, Task Management)
- **Footer**, scroll-to-top button, drawer navigation on mobile, top nav bar on desktop

## Architecture

Single `PortfolioBloc` owns the page state and scroll intents; widgets react via `BlocBuilder` / `BlocListener`.

```
Event                      BLoC                      State
LoadPortfolioData   ─►  load profile/skills/   ─►  loading → loaded(profile, skills, projects)
ScrollToSection     ─►  set scrollTarget       ─►  UI scrolls to section key
ScrollToTop         ─►  reset scroll           ─►  UI animates to top
```

```
lib/
├── main.dart
├── app/ (app.dart, bootstrap.dart)
├── routers/app_router.dart
├── core/utils/responsive.dart          # mobile / tablet / desktop breakpoints
└── features/
    ├── bloc/   portfolio_bloc · event · state
    ├── model/  profile_model · skill_model · project_model
    ├── view/   home_view · hero · about · skills · tech_globe · projects
    └── widgets/ nav bar, drawer, footer, cards, social icons, scroll_to_top
                three_d/ tech_globe · skills_cube · developer_avatar
```

Content (profile, skills, projects) lives in the model factories, so updating the site is a data change, not a UI change.

## Run & Build

```bash
git clone https://github.com/AnbuAnan/portfolio_flutter_web_mobile.git
cd portfolio_flutter_web_mobile
flutter pub get

flutter run -d chrome          # web
flutter run                    # mobile

flutter build web --release    # deploy build/web to GitHub Pages / Firebase Hosting
```

## Tech Stack

`flutter_bloc` · `equatable` · `go_router` · `flutter_screenutil` · `dio` · `connectivity_plus` · `animated_text_kit` · `flutter_staggered_animations` · `visibility_detector` · `vector_math` · `flutter_svg` · `url_launcher`

## Roadmap

- Deploy web build to GitHub Pages
- Replace sample projects with GeriCare, Turtle Walk and MyJSI case studies
- Blog / case-study pages

## Author

**Anand G** — Flutter Developer · [GitHub](https://github.com/AnbuAnan)
