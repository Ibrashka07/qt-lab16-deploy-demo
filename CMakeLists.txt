cmake_minimum_required(VERSION 3.16)
project(DeployDemo VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_INCLUDE_CURRENT_DIR ON)

find_package(Qt6 6.3 REQUIRED COMPONENTS Core Gui Widgets Sql Network Svg)
qt_standard_project_setup()

qt_add_executable(DeployDemo
    main.cpp
    mainwindow.cpp
    mainwindow.h
    aboutdialog.ui
)
target_link_libraries(DeployDemo PRIVATE
    Qt6::Core Qt6::Gui Qt6::Widgets Qt6::Sql Qt6::Network Qt6::Svg
)
if(MSVC)
    target_compile_options(DeployDemo PRIVATE /utf-8)
endif()

# resources.qrc illustrates the alternative mechanism; avoid registering paths twice.
qt_add_resources(DeployDemo "app_files"
    PREFIX "/"
    FILES icons/app.svg text/about.txt
)
set_target_properties(DeployDemo PROPERTIES WIN32_EXECUTABLE ON MACOSX_BUNDLE ON)

install(TARGETS DeployDemo BUNDLE DESTINATION . RUNTIME DESTINATION bin)
qt_generate_deploy_app_script(
    TARGET DeployDemo OUTPUT_SCRIPT deploy_script NO_UNSUPPORTED_PLATFORM_ERROR
)
install(SCRIPT ${deploy_script})

set(CPACK_PACKAGE_NAME "DeployDemo")
set(CPACK_PACKAGE_VENDOR "University")
set(CPACK_PACKAGE_CONTACT "University")
set(CPACK_PACKAGE_VERSION_MAJOR ${PROJECT_VERSION_MAJOR})
set(CPACK_PACKAGE_VERSION_MINOR ${PROJECT_VERSION_MINOR})
set(CPACK_PACKAGE_VERSION_PATCH ${PROJECT_VERSION_PATCH})
set(CPACK_PACKAGE_DESCRIPTION_SUMMARY "Учебное приложение для проверки дистрибутива")
set(CPACK_RESOURCE_FILE_LICENSE "${CMAKE_CURRENT_SOURCE_DIR}/README.md")
if(WIN32)
    set(CPACK_GENERATOR "ZIP;NSIS")
elseif(CMAKE_SYSTEM_NAME STREQUAL "Linux")
    set(CPACK_GENERATOR "TGZ;DEB")
else()
    set(CPACK_GENERATOR "TGZ")
endif()
include(CPack)

option(DEPLOYDEMO_BUILD_TESTS "Build an optional diagnostic smoke test" OFF)
if(DEPLOYDEMO_BUILD_TESTS)
    enable_testing()
    qt_add_executable(DeployDemoSmoke
        tests/diagnostics_smoke.cpp
        mainwindow.cpp mainwindow.h aboutdialog.ui
    )
    target_include_directories(DeployDemoSmoke PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}")
    target_link_libraries(DeployDemoSmoke PRIVATE
        Qt6::Core Qt6::Gui Qt6::Widgets Qt6::Sql Qt6::Network Qt6::Svg
    )
    if(MSVC)
        target_compile_options(DeployDemoSmoke PRIVATE /utf-8)
    endif()
    qt_add_resources(DeployDemoSmoke "test_app_files" PREFIX "/"
        FILES icons/app.svg text/about.txt
    )
    add_test(NAME deploydemo-diagnostics COMMAND DeployDemoSmoke)
    set_tests_properties(deploydemo-diagnostics PROPERTIES TIMEOUT 20)
endif()
