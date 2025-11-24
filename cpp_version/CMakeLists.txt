cmake_minimum_required(VERSION 3.20)
project(fortherecord VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_executable(fortherecord main.cpp)

target_compile_features(fortherecord PRIVATE cxx_std_20)
