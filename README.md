# DeployDemo · лабораторная работа №16

Учебное приложение Qt для проверки Release-сборки и дистрибутива.
Кнопка «Проверить окружение» выводит версии Qt, путь плагинов, доступные
драйверы и тест SQLite (две строки в памяти), наличие TLS/HTTPS, результат
отрисовки SVG и чтения встроенного текста. «О программе» открывает форму
Qt Designer с текстом из ресурсов.

## Сборка

Нужны CMake, компилятор C++17 и Qt 6 с Core, Gui, Widgets, Sql, Network,
Svg. Для Linux-развёртывания используйте современный комплект Qt 6,
поддерживающий Linux deploy из CMake. В Qt Creator откройте
`CMakeLists.txt`, выберите установленный Desktop Qt kit, настройте проект
и соберите в режиме Release.

### Windows (cmd.exe)

Скопируйте `env.example.bat` в `env.bat`, впишите пути к Qt, компилятору,
CMake и Ninja. Этот локальный файл исключён из Git. В каждом новом окне:

```bat
call env.bat
cmake --version
ninja --version
windeployqt --version
cmake -S . -B build\release -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="%QT_KIT%"
cmake --build build\release
scripts\deploy_windows.bat
dist\windows\DeployDemo.exe
```

Используйте `windeployqt` от того же комплекта. Если выходной каталог уже
существует, сначала перенесите его. Проверьте `platforms\qwindows.dll`,
`sqldrivers\qsqlite.dll`, обработчики TLS, SVG и реальный вид значка.
При необходимости скопируйте из того же комплекта `imageformats\qsvg.dll`
и `iconengines\qsvgicon.dll` в соответствующие папки дистрибутива.
Для комплекта MSVC может потребоваться официальный VC++ Redistributable.

### Linux

Собирайте на самой старой поддерживаемой системе вашей целевой группы.
Подставьте путь к Linux-комплекту Qt. Сценарий вызывает CMake deploy при
установке, не перезаписывает существующий результат и не принимает дерево
без библиотек Qt:

```sh
export CMAKE_PREFIX_PATH="/путь/к/Qt/комплекту"
bash scripts/deploy_linux.sh
./dist/linux/bin/DeployDemo
```

Файл `packaging/DeployDemo.desktop` можно использовать при отдельном
создании AppImage. Для обычного каталога передавайте его целиком.

### macOS (для проверки локальной сборки)

```sh
cmake -S . -B build/release -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_PREFIX_PATH="$HOME/Qt/6.11.2/macos"
cmake --build build/release --parallel
open build/release/DeployDemo.app
```

Проверка на macOS не заменяет проверку Windows и Linux.

## Проверка на чистой системе

Передайте всю папку дистрибутива в виртуальную машину без Qt, запустите
приложение и нажмите «Проверить окружение». Путь к плагинам должен вести
внутрь дистрибутива, в пробной таблице должно быть две строки, TLS должен
поддерживаться, SVG и текст должны загружаться. Поддержка TLS и наличие
схемы HTTPS не означают, что выполнен сетевой запрос: диагностика не
обращается к интернету. Для проверки UIC откройте «О программе».

Для дополнительной проверки соберите с `-DDEPLOYDEMO_BUILD_TESTS=ON`.
Команда `ctest --test-dir build/release --output-on-failure` проверяет
отчёт диагностики и форму «О программе» на машине сборки. Тест не
заменяет запуск дистрибутива на чистой системе.
