if(NOT DEFINED COMPILER)
  message(FATAL_ERROR "COMPILER is not defined")
endif()

if(NOT DEFINED INPUT)
  message(FATAL_ERROR "INPUT is not defined")
endif()

if(NOT DEFINED OUTPUT)
  message(FATAL_ERROR "OUTPUT is not defined")
endif()

if(NOT DEFINED STAMP)
  message(FATAL_ERROR "STAMP is not defined")
endif()

execute_process(
  COMMAND "${COMPILER}" "${INPUT}" "${OUTPUT}"
  RESULT_VARIABLE RC
  OUTPUT_VARIABLE COMPILER_STDOUT
  ERROR_VARIABLE COMPILER_STDERR
)

if(RC EQUAL 0)
  message(FATAL_ERROR
    "Invalid test unexpectedly succeeded: ${INPUT}\n"
    "stdout:\n${COMPILER_STDOUT}\n"
    "stderr:\n${COMPILER_STDERR}\n"
  )
endif()

file(WRITE "${STAMP}" "semantic error was reported as expected\n")
