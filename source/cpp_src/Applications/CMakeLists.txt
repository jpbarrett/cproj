include_directories(${CMAKE_CURRENT_SOURCE_DIR}/../Message/include)
include_directories(${CMAKE_CURRENT_SOURCE_DIR}/../Utilities/include)
include_directories(${CMAKE_CURRENT_SOURCE_DIR}/../Core/include)

set (TEST_LIBS m)

set(SOURCE_BASENAMES
    helloworld
)

foreach( BASENAME ${SOURCE_BASENAMES} )
    add_executable( ${BASENAME} ${BASENAME}.cc )
    target_link_libraries( ${BASENAME} ${TEST_LIBS})
    add_test(NAME ${BASENAME}_test COMMAND ${BASENAME})
endforeach( BASENAME )

cproj_install_executables( ${SOURCE_BASENAMES} )
