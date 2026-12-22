
{} (:schema-version |1)
  :modules $ {}
    |Respo/respo-router.calcit $ {} (:commit |3083e13697abbaa383ffd971efc714a6cd346215)
      :ref-kind :tag
      :reference |0.12.38
      :repository |Respo/respo-router.calcit
      :dependencies $ {} $ |Respo/respo.calcit |0.20.21
    |Respo/respo.calcit $ {} (:commit |20ecaa6db16bc2aa86a5d2ef31611210dbf07684)
      :ref-kind :tag
      :reference |0.20.21
      :repository |Respo/respo.calcit
      :dependencies $ {} $ |calcit-lang/js-ffi |0.2.52
    |calcit-lang/js-ffi $ {} (:commit |1923a2f853579ddaeb87caa48cbf71a2c8406b3f)
      :ref-kind :tag
      :reference |0.2.55
      :repository |calcit-lang/js-ffi
      :dependencies $ {}
    |calcit-lang/skir $ {} (:commit |46332ecfc7bc30c7823739ef6696270f07f875e5)
      :ref-kind :tag
      :reference |0.0.59
      :repository |calcit-lang/skir
      :dependencies $ {} (|Respo/respo-router.calcit |0.12.38)
        |calcit-lang/js-ffi |0.2.52
