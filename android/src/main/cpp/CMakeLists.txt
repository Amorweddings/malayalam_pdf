cmake_minimum_required(VERSION 3.10.2)

project("malayalam_pdf")

# HarfBuzz setup (Assuming HarfBuzz is added as a subdirectory or a static library)
# For this example, we'll assume the user will place harfbuzz source in 'harfbuzz' folder
# set(HB_HAVE_FREETYPE ON)
# add_subdirectory(harfbuzz)

add_library(
        malayalam_pdf
        SHARED
        malayalam_pdf.cpp
)

# find_library(
#         log-lib
#         log
# )

target_link_libraries(
        malayalam_pdf
        # harfbuzz
        # ${log-lib}
)
