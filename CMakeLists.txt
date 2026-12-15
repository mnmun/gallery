cmake_minimum_required(VERSION 3.20)

project(gallery VERSION 1.0.0)

include(FeatureSummary)

set(QT6_MIN_VERSION 6.5)
set(KF6_MIN_VERSION 6.0)

find_package(ECM ${KF6_MIN_VERSION} REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${CMAKE_MODULE_PATH} ${ECM_MODULE_PATH})

include(KDEInstallDirs)
include(KDECMakeSettings)
include(KDECompilerSettings NO_POLICY_SCOPE)
include(ECMFindQmlModule)
include(ECMQmlModule)
include(ECMSetupVersion)
include(ECMGenerateHeaders)

ecm_setup_version(${PROJECT_VERSION}
  VARIABLE_PREFIX GALLERY
  VERSION_HEADER "${CMAKE_CURRENT_BINARY_DIR}/src/version-gallery.h"
)

find_package(Qt6 ${QT6_MIN_VERSION} REQUIRED COMPONENTS
  Core
  Quick
  Test
  Gui
  QuickControls2
  Widgets
)
find_package(KF6 ${KF6_MIN_VERSION} REQUIRED COMPONENTS
  Kirigami
  I18n
  CoreAddons
  QQC2DesktopStyle
  IconThemes
  KIO
)

ecm_find_qmlmodule(org.kde.kirigami REQUIRED)

if (ANDROID)
  configure_file(${CMAKE_CURRENT_SOURCE_DIR}/android/version.gradle.in ${CMAKE_BINARY_DIR}/version.gradle)
endif()

add_subdirectory(src)

install(PROGRAMS com.github.mnmun.gallery.desktop DESTINATION ${KDE_INSTALL_APPDIR})
install(FILES com.github.mnmun.gallery.metainfo.xml DESTINATION ${KDE_INSTALL_METAINFODIR})

feature_summary(WHAT ALL INCLUDE_QUIET_PACKAGES FATAL_ON_MISSING_REQUIRED_PACKAGES)

ki18n_install(po)
