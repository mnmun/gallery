add_executable(gallery)

ecm_add_qml_module(gallery
  URI
  org.kde.gallery
)

target_sources(gallery
  PRIVATE
  main.cpp
  resources.qrc
)

target_link_libraries(gallery
  PRIVATE
  Qt6::Quick
  Qt6::Qml
  Qt6::Gui
  Qt6::QuickControls2
  Qt6::Widgets
  KF6::I18n
  KF6::I18nQml
  KF6::CoreAddons
  KF6::IconThemes
  KF6::KIOFileWidgets
)

install(TARGETS gallery ${KDE_INSTALL_TARGETS_DEFAULT_ARGS})
