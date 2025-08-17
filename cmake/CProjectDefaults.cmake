macro(cproj_install_headers)
    install(FILES ${ARGN} DESTINATION ${INCLUDE_INSTALL_DIR})
endmacro()

macro(cproj_install_libraries)
    install(TARGETS ${ARGN} EXPORT hopsTargets DESTINATION ${LIB_INSTALL_DIR})
    set_property(GLOBAL APPEND PROPERTY MODULE_TARGETS ${ARGN})
    set_target_properties(${ARGN} PROPERTIES INSTALL_NAME_DIR ${LIB_INSTALL_DIR})
endmacro()

macro(cproj_install_executables)
    install(TARGETS ${ARGN} EXPORT hopsTargets DESTINATION ${BIN_INSTALL_DIR})
endmacro()

macro (cproj_add_cflag CFLAG)
  set (CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -D${CFLAG}")
endmacro()

macro (cproj_add_cxxflag CFLAG)
  set (CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -D${CFLAG}")
endmacro()

macro(cproj_install_data)
    install(FILES ${ARGN} DESTINATION ${${PROJECT_NAME}_DATA_INSTALL_DIR})
endmacro()

macro(cproj_install_config)
    install(FILES ${ARGN} DESTINATION ${${PROJECT_NAME}_CONFIG_INSTALL_DIR})
endmacro()

macro(cproj_install_doc)
    install(FILES ${ARGN} DESTINATION ${${PROJECT_NAME}_DOC_INSTALL_DIR})
endmacro()

#to match automake build
macro(cproj_install_share_text)
    install(FILES ${ARGN} DESTINATION ${SHARE_TEXT_INSTALL_DIR})
endmacro()

macro(cproj_install_share_vhelp)
    install(FILES ${ARGN} DESTINATION ${SHARE_VHELP_INSTALL_DIR})
endmacro()

#for explicitly setting options for extern submodules
macro(set_option OPT VAL)
  set("${OPT}" "${VAL}" CACHE INTERNAL "Setting ${OPT}" FORCE)
endmacro()

# Compiler version check and C++11 support
if(CMAKE_CXX_COMPILER_ID MATCHES "GNU")
    set(COMPILER_IS_GNU 1)
    set(COMPILER_ID "GNU")
    if(NOT CMAKE_CXX_COMPILER_VERSION)
        exec_program(${CMAKE_C_COMPILER} ARGS "-dumpversion" OUTPUT_VARIABLE CMAKE_CXX_COMPILER_VERSION)
    endif()
    set(COMPILER_VERSION ${CMAKE_CXX_COMPILER_VERSION})

elseif(CMAKE_CXX_COMPILER_ID MATCHES "Clang")
    if(CMAKE_SYSTEM_NAME MATCHES "Darwin")
        set(COMPILER_IS_XCODE 1)
        set(COMPILER_ID "Xcode")
        if(NOT CMAKE_CXX_COMPILER_VERSION)
            exec_program(${CMAKE_C_COMPILER} ARGS "-v" OUTPUT_VARIABLE _xcode_version_info)
            string(REGEX REPLACE "^.*\\ ([0-9]+\\.[0-9]+).*$" "\\1" CMAKE_CXX_COMPILER_VERSION "${_xcode_version_info}")
        endif()
    else()
        set(COMPILER_IS_CLANG 1)
        set(COMPILER_ID "Clang")
        if(NOT CMAKE_CXX_COMPILER_VERSION)
            exec_program(${CMAKE_C_COMPILER} ARGS "-v" OUTPUT_VARIABLE _clang_version_info)
            string(REGEX REPLACE "^.*\\ ([0-9]+\\.[0-9]+).*$" "\\1" CMAKE_CXX_COMPILER_VERSION "${_clang_version_info}")
        endif()
    endif()
    set(COMPILER_VERSION ${CMAKE_CXX_COMPILER_VERSION})

else()
    message(FATAL_ERROR "Unknown or unsupported compiler: ${CMAKE_CXX_COMPILER_ID}")
endif()

include(CheckCXXCompilerFlag)
CHECK_CXX_COMPILER_FLAG("-std=c++11" COMPILER_SUPPORTS_CXX11)
CHECK_CXX_COMPILER_FLAG("-std=c++0x" COMPILER_SUPPORTS_CXX0X)
CHECK_CXX_COMPILER_FLAG("-std=c++17" COMPILER_SUPPORTS_CXX17)


macro(cproj_require_clang_version VERSION)
    if(COMPILER_IS_CLANG)
        if(COMPILER_VERSION VERSION_LESS ${VERSION})
            message(FATAL_ERROR "Clang version >= ${VERSION} is required.")
        endif()
    endif()
endmacro()

macro(cproj_require_xcode_version VERSION)
    if(COMPILER_IS_XCODE)
        if(COMPILER_VERSION VERSION_LESS ${VERSION})
            message(FATAL_ERROR "Xcode Clang version >= ${VERSION} is required.")
        endif()
    endif()
endmacro()

macro(cproj_require_gcc_version VERSION)
    if(COMPILER_IS_GNU)
        if(COMPILER_VERSION VERSION_LESS ${VERSION})
            message(FATAL_ERROR "GCC version >= ${VERSION} is required.")
        endif()
    endif()
endmacro()

macro(cproj_require_cpp11)
    if (COMPILER_IS_GNU AND NOT COMPILER_VERSION VERSION_LESS "6.0.0")
        # do nothing, g++ 6.x has c++14 support activated by default#
    else()
        if(COMPILER_SUPPORTS_CXX11)
            set( CXX11_FLAG "-std=c++11" )
        elseif(COMPILER_SUPPORTS_CXX0X)
            set( CXX11_FLAG "-std=c++0x" )
        else()
            message(FATAL_ERROR "Compiler ${CMAKE_CXX_COMPILER} has no C++11 support.")
        endif()
        if (NOT "${CMAKE_CXX_FLAGS}" MATCHES "\\-std\\=c\\+\\+")
            set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} ${CXX11_FLAG}" )
        endif()
        SET_PROPERTY(GLOBAL PROPERTY CXX11_FLAG ${CXX11_FLAG})
    endif()
    set_option(CMAKE_CXX_STANDARD 11)
endmacro()

macro(cproj_require_cpp17)
    if (COMPILER_IS_GNU AND NOT COMPILER_VERSION VERSION_LESS "6.0.0")
        # do nothing, g++ 6.x has c++14 support activated by default#
    else()
        if(COMPILER_SUPPORTS_CXX17)
            set( CXX17_FLAG "-std=c++17" )
        else()
            message(FATAL_ERROR "Compiler ${CMAKE_CXX_COMPILER} has no C++17 support.")
        endif()
        if (NOT "${CMAKE_CXX_FLAGS}" MATCHES "\\-std\\=c\\+\\+")
            set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} ${CXX17_FLAG}" )
        endif()
        SET_PROPERTY(GLOBAL PROPERTY CXX17_FLAG ${CXX17_FLAG})
    endif()

    set_option(CMAKE_CXX_STANDARD 17)
endmacro()

macro( cproj_internal_include_directories )

    foreach(dir ${ARGN})
        #message("${dir}")
        if(NOT IS_ABSOLUTE ${dir})
            set(dir ${CMAKE_CURRENT_SOURCE_DIR}/${dir})
        endif()
        list(APPEND MODULE_HEADER_DIRS ${dir})
    endforeach()

    list( LENGTH MODULE_HEADER_DIRS LL)
    if( LL GREATER 1 )
        list( REMOVE_DUPLICATES MODULE_HEADER_DIRS )
    endif()

    if (CMAKE_CURRENT_SOURCE_DIR STRGREATER PROJECT_SOURCE_DIR)
        set (MODULE_HEADER_DIRS ${MODULE_HEADER_DIRS} PARENT_SCOPE)
    endif()

    include_directories( ${MODULE_HEADER_DIRS} )

endmacro()


macro( cproj_external_include_directories )

    list( APPEND EXTERNAL_INCLUDE_DIRS ${ARGN} )

    list( LENGTH EXTERNAL_INCLUDE_DIRS LL)
    if( LL GREATER 1 )
        list( REMOVE_ITEM EXTERNAL_INCLUDE_DIRS SYSTEM )
        list( REMOVE_DUPLICATES EXTERNAL_INCLUDE_DIRS )
    endif()

    if (CMAKE_CURRENT_SOURCE_DIR STRGREATER PROJECT_SOURCE_DIR)
        #message("CMAKE_CURRENT_SOURCE_DIR: ${CMAKE_CURRENT_SOURCE_DIR} -- PROJECT_SOURCE_DIR: ${PROJECT_SOURCE_DIR}")
        set( EXTERNAL_INCLUDE_DIRS ${EXTERNAL_INCLUDE_DIRS} PARENT_SCOPE )
    endif()

    include_directories( ${ARGN} )

endmacro()

macro (add_cflag CFLAG)
    set (CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -D${CFLAG}")
    set (CMAKE_CXX_FLAGS ${CMAKE_CXX_FLAGS} PARENT_SCOPE)
endmacro()

