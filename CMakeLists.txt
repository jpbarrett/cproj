cmake_minimum_required(VERSION 3.11)
project(cexample)
set(CMAKE_MODULE_PATH ${PROJECT_SOURCE_DIR}/cmake )

include(CProjectDefaults)

if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE "Release" CACHE STRING "Choose the type of build, options are: Debug Release RelWithDebInfo MinSizeRel." FORCE)
endif(NOT CMAKE_BUILD_TYPE)

if (CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
    set (CMAKE_INSTALL_PREFIX "${PROJECT_SOURCE_DIR}/install" CACHE PATH "default install path" FORCE )
endif()

#define install directories
set(INCLUDE_INSTALL_DIR "${CMAKE_INSTALL_PREFIX}/include")
set(LIB_INSTALL_DIR "${CMAKE_INSTALL_PREFIX}/lib")
set(BIN_INSTALL_DIR "${CMAKE_INSTALL_PREFIX}/bin")

file(MAKE_DIRECTORY ${INCLUDE_INSTALL_DIR})
file(MAKE_DIRECTORY ${LIB_INSTALL_DIR})
file(MAKE_DIRECTORY ${BIN_INSTALL_DIR})

#use c++11
set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED TRUE)
set(CMAKE_CXX_EXTENSIONS FALSE)
cproj_require_cpp11()

#some extra flags
set( CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -Wall -Wextra" )
set( CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -Wall -Wextra -pthread" )
message(STATUS "Using compiler ${COMPILER_ID} ${COMPILER_VERSION}")

find_package(PkgConfig REQUIRED)

#options for triggering additional dependencies
option( ENABLE_TEST "Build developer tests." OFF)

#add an option to turn on/off debug messages, off by default
option(ENABLE_DEBUG_MSG "Enable passing of debug messages" OFF)
if(ENABLE_DEBUG_MSG)
    cproj_add_cxxflag(ENABLE_DEBUG_MSG)
endif(ENABLE_DEBUG_MSG)

#convenience variables
set(CPPSOURCE ${CMAKE_CURRENT_SOURCE_DIR}/source/cpp_src)
set(SHSOURCE ${CMAKE_CURRENT_SOURCE_DIR}/source/bash_src)
set(EXTERN_HLIBS ${CMAKE_CURRENT_SOURCE_DIR}/extern)

#source sub directories (in order of dependence)
# add_subdirectory( ${CPPSOURCE}/Message)
# add_subdirectory( ${CPPSOURCE}/Utilities)
# add_subdirectory( ${CPPSOURCE}/Core)
add_subdirectory( ${CPPSOURCE}/Applications)

#configure env script
configure_file( ${SHSOURCE}/cexample-env.sh.cmake ${CMAKE_CURRENT_BINARY_DIR}/cexample-env.sh @ONLY)
install( PROGRAMS ${CMAKE_CURRENT_BINARY_DIR}/cexample-env.sh DESTINATION ${BIN_INSTALL_DIR} )
