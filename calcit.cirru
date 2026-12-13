
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :node)
      :feature-policy $ {}
      :modules $ [] |skir/ |js-ffi/
      :type-slots $ {}
  :files $ {}
    'app.config $ %{} 'FileEntry
      :defs $ {}
        '*configs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *configs None
          :examples $ []
          :schema $ quote $ Ref (Option schema/Config)
        'ChalkHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait ChalkHost
            .red $ Fn app.config/ChalkHost String $ -> String
            .gray $ Fn app.config/ChalkHost String $ -> String
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'FileStatsHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait FileStatsHost (:mtime-ms 'Number) (:ctime-ms 'Number)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
          :schema $ quote Trait
        'FileWatchHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait FileWatchHost
            .watch-file! $ Fn app.config/FileWatchHost String JsObject
              Fn app.config/FileStatsHost app.config/FileStatsHost $ -> Unit
              -> JsObject
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
          :schema $ quote Trait
        'Json5ParserHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait Json5ParserHost
            .parse $ Fn app.config/Json5ParserHost String $ -> JsValue
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'chalk-host $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn chalk-host () (js-cast chalk 'app.config/ChalkHost)
          :examples $ []
          :schema $ quote $ Fn (-> ChalkHost) (:features :js-ffi)
        'detect-config-file! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn detect-config-file! ()
            if (node/file-exists? |config.cirru) (Some |config.cirru) None
          :examples $ []
          :schema $ quote $ Fn
            -> $ Option String
        'json->edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn json->edn (v)
            match v
              (:null)
                Result :ok $ EdnValue :nil
              (:bool b)
                Result :ok $ EdnValue :bool b
              (:number n)
                Result :ok $ EdnValue :number n
              (:string s)
                Result :ok $ EdnValue :string s
              (:array xs)
                match (json->edn-list xs)
                  (:err e)
                    Result :err $ str e
                  (:ok list-val)
                    Result :ok $ EdnValue :list list-val
              (:object m)
                match (json->edn-object m)
                  (:err e)
                    Result :err $ str e
                  (:ok out-map)
                    Result :ok $ EdnValue :map out-map
          :examples $ []
          :schema $ quote $ Fn JsonValue
            -> $ Result EdnValue String
        'json->edn-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn json->edn-list (xs)
            .foldl xs
              Result :ok $ []
              fn (acc item)
                hint-fn $ Fn
                  Result (List EdnValue) String
                  , JsonValue $ ->
                    Result (List EdnValue) String
                match acc
                  (:err e) (Result :err e)
                  (:ok out)
                    match (json->edn item)
                      (:err e) (Result :err e)
                      (:ok ev)
                        Result :ok $ append out ev
          :examples $ []
          :schema $ quote $ Fn (List JsonValue)
            -> $ Result (List EdnValue) String
        'json->edn-object $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn json->edn-object (m)
            .foldl
              &set:to-list $ keys m
              Result :ok $ {}
              fn (acc k)
                hint-fn $ Fn
                  Result (Map EdnValue EdnValue) String
                  , String $ ->
                    Result (Map EdnValue EdnValue) String
                match acc
                  (:err e) (Result :err e)
                  (:ok out)
                    let
                        norm-k $ if
                          and (.starts-with? k |:)
                            > (count k) 1
                          .slice k 1
                          , k
                        tag-k $ EdnValue :tag norm-k
                      if (contains? out tag-k)
                        Result :err $ str "|duplicate key after normalization: " norm-k
                        match (get m k)
                          (:none) (Result :ok out)
                          (:some item)
                            match (json->edn item)
                              (:err e) (Result :err e)
                              (:ok ev)
                                Result :ok $ assoc out tag-k ev
          :examples $ []
          :schema $ quote $ Fn (Map String JsonValue)
            -> $ Result (Map EdnValue EdnValue) String
        'load-config! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn load-config! ()
            let
                selected $ match (node/argv-at 2)
                  (:some path) (Some path)
                  (:none) (detect-config-file!)
              match selected
                (:none)
                  do (println "|No config file: config.cirru") false
                (:some config-path)
                  if-not (node/file-exists? config-path)
                    do (println "|Not found:" config-path) false
                    do
                      println "|Running at" $ node/cwd
                      if (load-config-from-file! config-path)
                        do
                          .watch-file! (js-cast fs 'app.config/FileWatchHost) config-path
                            js-object $ :interval 100
                            fn (current previous)
                              hint-fn $ Fn FileStatsHost FileStatsHost (-> Unit) (:features :js-ffi)
                              when
                                or
                                  not= (.-mtime-ms current) (.-mtime-ms previous)
                                  not= (.-ctime-ms current) (.-ctime-ms previous)
                                load-config-from-file! config-path
                              , &unit
                          , true
                        , false
          :examples $ []
          :schema $ quote $ Fn (-> Bool) (:features :io :js-ffi :state)
        'load-config-from-file! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn load-config-from-file! (config-path)
            match
              try-js $ let
                  ext $ node/path-extname config-path
                  content $ node/read-text! config-path
                match ext
                  |.cirru $ let
                      normalized $ .replace (.replace content "|:: :file " "|[] :file ") "|:: :file\n" "|[] :file\n"
                    edn:parse normalized
                  |.json $ match (json:parse content)
                    (:ok j) (json->edn j)
                    (:err e)
                      Result :err $ str e
                  |.json5 $ let
                      parsed $ .parse (js-cast JSON5 'app.config/Json5ParserHost) content
                      json-text $ decode-map-as
                        js/JSON.stringify parsed $ fn (_k v)
                          hint-fn $ Fn String JsValue (-> JsValue) (:features :js-ffi)
                          when
                            and
                              not $ js-value:nullish? v
                              =
                                decode-map-as (js/Object.prototype.toString.call v) 'String
                                , "|[object Number]"
                              not $ decode-map-as (js/Number.isFinite v) 'Bool
                            raise "|Non-finite number in JSON5 config"
                          , v
                        , 'String
                    match (json:parse json-text)
                      (:ok j) (json->edn j)
                      (:err e)
                        Result :err $ str e
                  _ $ Result :err $ str "|Unknown config file: " config-path
              (:err error)
                do (eprintln error) false
              (:ok raw-res)
                match raw-res
                  (:err error)
                    do (eprintln error) false
                  (:ok raw)
                    match (decode-config raw)
                      (:ok config)
                        do
                          reset! *configs $ Some config
                          println "|Loaded config from" config-path
                          , true
                      (:err message)
                        do (eprintln message) false
          :examples $ []
          :schema $ quote $ Fn String (-> Bool) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
          :require (|chalk :default chalk) (|json5 :default JSON5)
            app.router :refer $ decode-config
            app.schema :as schema
            js-ffi.node :as node
            |node:fs :default fs
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*proxy $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *proxy (create-proxy!)
          :examples $ []
          :schema $ quote $ Ref ProxyHost
        'FileMethod $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct FileMethod (:path String) (:code Number) (:delay Number)
          :examples $ []
          :schema $ quote StructDef
        'FileReply $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct FileReply (:code Number) (:message String)
            :headers $ Map Tag String
            :body String
          :examples $ []
          :schema $ quote StructDef
        'FileResponseValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion FileResponseValue Number String (Map Tag String)
          :examples $ []
          :schema $ quote UnionDef
        'HttpProxyFactoryHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait HttpProxyFactoryHost
            .create-proxy! $ Fn app.main/HttpProxyFactoryHost JsObject $ -> app.main/ProxyHost
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :create-proxy! |createProxy
          :schema $ quote Trait
        'ProxyHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait ProxyHost
            .web $ Fn app.main/ProxyHost js-ffi.node/NodeRequestHost js-ffi.node/NodeServerResponseHost JsObject $ -> Unit
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'RequestOutcome $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion RequestOutcome Tag (Map Tag FileResponseValue)
            Fn
              Fn (Map Tag FileResponseValue) (-> Unit)
              -> Unit
          :examples $ []
          :schema $ quote UnionDef
        'RouteMethod $ %{} 'CodeEntry
          :doc "|Distinguish missing methods, checked file handlers and raw diagnostic input."
          :code $ quote $ defenum RouteMethod (:missing) (:file FileMethod) (:unknown EdnValue)
          :examples $ []
          :schema $ quote EnumDef
        'checked-response $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn checked-response (response)
            decode-map-as response $ Map Tag FileResponseValue
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Map Tag FileResponseValue
            :generics Input
        'create-proxy! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn create-proxy! ()
            .create-proxy! (js-cast http-proxy 'app.main/HttpProxyFactoryHost) (js-object)
          :examples $ []
          :schema $ quote $ Fn (-> ProxyHost) (:features :js-ffi)
        'decode-file-method $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-file-method (info)
            match info
              (:map _)
                match (app.router/edn-map->string-map info)
                  (:err _) None
                  (:ok norm)
                    let
                        is-file $ match (get norm |type)
                          (:some item)
                            match item
                              (:tag s) (= s |file)
                              (:string s)
                                or (= s |file) (= s |:file)
                              _ false
                          (:none) false
                      if is-file (decode-file-method-map norm) None
              (:list xs)
                let
                    is-file $ match (nth xs 0)
                      (:some item)
                        match item
                          (:tag s) (= s |file)
                          _ false
                      (:none) false
                    code-opt $ match (nth xs 1)
                      (:some item)
                        match item
                          (:number n) (Some n)
                          _ None
                      (:none) None
                    path-opt $ match (nth xs 2)
                      (:some item)
                        match item
                          (:string s) (Some s)
                          _ None
                      (:none) None
                  if is-file
                    match code-opt
                      (:some code)
                        match path-opt
                          (:some path)
                            let
                                delay $ .unwrap-or (nth xs 3) (EdnValue :nil)
                              try-file-method path (EdnValue :number code) delay
                          (:none) None
                      (:none) None
                    , None
              _ None
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Option FileMethod
        'decode-file-method-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-file-method-map (m)
            let
                path-opt $ match (get m |file)
                  (:some item)
                    match item
                      (:string s) (Some s)
                      _ None
                  (:none) None
                code $ .unwrap-or (get m |code) (EdnValue :number 200)
                delay $ .unwrap-or (get m |delay) (EdnValue :number 0)
              match path-opt
                (:none) None
                (:some path) (try-file-method path code delay)
          :examples $ []
          :schema $ quote $ Fn (Map String EdnValue)
            -> $ Option FileMethod
        'edn->json $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn->json (v)
            match v
              (:nil) (JsonValue :null)
              (:bool b) (JsonValue :bool b)
              (:number n) (JsonValue :number n)
              (:string s) (JsonValue :string s)
              (:tag s) (JsonValue :string s)
              (:symbol s) (JsonValue :string s)
              (:list xs)
                JsonValue :array $ map xs edn->json
              (:set xs)
                JsonValue :array $ map (&set:to-list xs) edn->json
              (:map m)
                JsonValue :object $ .foldl
                  &set:to-list $ keys m
                  {}
                  fn (acc k)
                    hint-fn $ Fn (Map String JsonValue) EdnValue $ -> (Map String JsonValue)
                    let
                        key-str $ match k
                          (:tag s) s
                          (:string s) s
                          (:symbol s) s
                          _ $ .to-edn k
                      match (get m k)
                        (:some item)
                          assoc acc key-str $ edn->json item
                        (:none) acc
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> JsonValue)
        'edn-map->json $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-map->json (m)
            JsonValue :object $ .foldl
              &set:to-list $ keys m
              {}
              fn (acc k)
                hint-fn $ Fn (Map String JsonValue) String $ -> (Map String JsonValue)
                match (get m k)
                  (:some item)
                    assoc acc k $ edn->json item
                  (:none) acc
          :examples $ []
          :schema $ quote $ Fn (Map String EdnValue) (-> JsonValue)
        'file-method $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn file-method (filename code delay)
            match (try-file-method filename code delay)
              (:some m) m
              (:none) (raise "|file method :code and :delay must be numbers")
          :examples $ []
          :schema $ quote $ Fn String EdnValue EdnValue (-> FileMethod)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-legacy-defaults)
            :code $ quote $ do
              assert= 202 $ :code $ file-method |fixture.json (EdnValue :number 202) (EdnValue :number 7)
              assert= 7 $ :delay $ file-method |fixture.json (EdnValue :number 202) (EdnValue :number 7)
              assert= 0 $ :code $ file-method |fixture.json (EdnValue :number 0) (EdnValue :number 0)
              assert= 200 $ :code $ file-method |fixture.json (EdnValue :nil) (EdnValue :nil)
              assert= 200 $ :code $ file-method |fixture.json (EdnValue :bool false) (EdnValue :bool false)
              assert= 0 $ :delay $ file-method |fixture.json (EdnValue :bool false) (EdnValue :bool false)
            :tags $ #{} :unit
        'handle-request! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn handle-request! (req res)
            let
                config $ .unwrap-or @*configs schema/default-config
                routes $ :routes config
                fallback-host $ :fallback-host config
                request-url $ :url req
                request-method $ :method req
                original-request $ .unwrap $ :original-request req
                pathname $ .unwrap-or
                  first $ split request-url |?
                  , |
                segments $ split-path pathname
                rule-result $ find-match-rule segments routes
                cors-header $ {} (:Access-Control-Allow-Credentials |true) (:Access-Control-Allow-Methods |PUT,POST,DELETE)
                  :Access-Control-Allow-Origin $ .unwrap-or (node/request-header original-request |origin) |
                  :Access-Control-Allow-Headers |Content-Type
              cond
                  = pathname |/
                  assert-type
                    checked-response $ {} (:code 200) (:message |OK)
                      :headers $ .merge cors-header schema/json-header
                      :body $ js/JSON.stringify
                        js-object (:message "|This is a data mocking server.")
                          :choices $ calcit.js/to-js-data $ encode-map-as (list-paths routes) (List app.path/PathChoice)
                        , nil 2
                    , RequestOutcome
                (= :options request-method)
                  assert-type
                    checked-response $ {} (:code 200) (:message |OK) (:headers cors-header) (:body |OK)
                    , RequestOutcome
                (= pathname |/favicon.ico)
                  assert-type
                    checked-response $ {} (:code 301)
                      :headers $ {} $ :Location |http://cdn.tiye.me/logo/jimeng-360x360.png
                    , RequestOutcome
                true $ match (lookup-route-method rule-result request-method)
                  (:missing)
                    if (not= fallback-host |)
                      do
                        println $ .gray (chalk-host) (str "|proxy to " fallback-host "| " pathname)
                        match
                          try-js $ .web @*proxy original-request res $ js-object (:target fallback-host)
                          (:ok _) &unit
                          (:err err)
                            do (eprintln "|Failed to access fallback host" err) &unit
                        assert-type :effect RequestOutcome
                      assert-type
                        do (println 404 pathname)
                          checked-response $ {} (:code 400) (:message "|Not matching")
                            :headers $ .merge cors-header schema/json-header
                            :body $ js/JSON.stringify
                              js-object
                                :message $ str "|No matching path for " pathname
                                :reason $ match rule-result
                                  (:found rule)
                                    js-object (:ok? true)
                                      :rule $ json-value->js $ edn-map->json (:raw rule)
                                  (:missing remaining choices)
                                    js-object (:ok? false)
                                      :segments $ calcit.js/to-js-data remaining
                                      :choices $ calcit.js/to-js-data choices
                              , nil 2
                        , RequestOutcome
                  (:file file)
                    assert-type
                      fn (send!)
                        hint-fn $ Fn
                          Fn (Map Tag FileResponseValue) (-> Unit)
                          -> Unit
                        respond-with-file! (:path file) pathname (:code file) (:delay file) cors-header $ fn (reply)
                          send! $ {}
                            :code $ :code reply
                            :message $ :message reply
                            :headers $ :headers reply
                            :body $ :body reply
                      , RequestOutcome
                  (:unknown info)
                    if (legacy-enum? info)
                      assert-type
                        do (eprintln 400 info)
                          checked-response $ {} (:code 400) (:message "|Unknown config")
                            :headers $ .merge cors-header schema/json-header
                            :body $ js/JSON.stringify
                              js-object
                                :message $ str "|No matching path for " pathname
                                :reason $ json-value->js $ edn->json info
                              , nil 2
                        , RequestOutcome
                      assert-type
                        do (println "|Bad result for rule" pathname request-method info)
                          checked-response $ {} (:code 400) (:message "|Unknown request")
                            :headers $ .merge cors-header schema/json-header
                            :body $ js/JSON.stringify $ js-object (:code 400) (:message "|Unknown rule")
                              :rule $ match rule-result
                                (:found rule)
                                  json-value->js $ edn-map->json $ :raw rule
                                (:missing _ _)
                                  js-value:from $ js-object
                              :info $ json-value->js $ edn->json info
                        , RequestOutcome
          :examples $ []
          :schema $ quote $ Fn skir.schema/Request node/NodeServerResponseHost (-> RequestOutcome) (:features :io :js-ffi :state)
        'json-value->js $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn json-value->js (v)
            js-value:from $ js/JSON.parse $ .to-json v
          :examples $ []
          :schema $ quote $ Fn JsonValue (-> JsValue) (:features :js-ffi)
        'legacy-enum? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn legacy-enum? (value)
            match value
              (:list _) true
              _ false
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Bool)
        'lookup-route-method $ %{} 'CodeEntry
          :doc "|Use validated standard methods and preserve lazy decoding for extension verbs."
          :code $ quote $ defn lookup-route-method (result method)
            match result
              (:missing _ _) (RouteMethod :missing)
              (:found rule)
                let
                    method-key $ to-string method
                  match
                    get (:raw rule) method-key
                    (:none) (RouteMethod :missing)
                    (:some raw)
                      match raw
                        (:nil) (RouteMethod :missing)
                        _ $ match
                          if
                            contains? (#{} |get |post |put |delete) method-key
                            get (:file-methods rule) method-key
                            decode-file-method raw
                          (:some file) (RouteMethod :file file)
                          (:none) (RouteMethod :unknown raw)
          :examples $ []
          :schema $ quote $ Fn app.path/RouteMatch Tag (-> RouteMethod)
          :tests $ [] $ %{} 'TestEntry (:name |classified-legacy-methods)
            :code $ quote $ let
                raw $ {}
                  |path $ EdnValue :string |/example
                  |post $ EdnValue :nil
                  |get $ EdnValue :list $ [] (EdnValue :tag |file) (EdnValue :number 202) (EdnValue :string |fixture.json)
                  |head $ EdnValue :list $ [] (EdnValue :tag |other) (EdnValue :number 400) (EdnValue :string |legacy)
                route $ .unwrap $ app.router/decode-route raw
                found $ app.path/RouteMatch :found route
              assert= (RouteMethod :missing) (lookup-route-method found :post)
              assert= (RouteMethod :missing) (lookup-route-method found :patch)
              assert=
                RouteMethod :file $ FileMethod :path |fixture.json :code 202 :delay 0
                lookup-route-method found :get
              assert=
                RouteMethod :unknown $ EdnValue :list $ [] (EdnValue :tag |other) (EdnValue :number 400) (EdnValue :string |legacy)
                lookup-route-method found :head
            :tags $ #{} :unit
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! () (calcit.js/load-console-formatter!)
            when-not (load-config!) (node/exit! 1)
            skir/create-server! handle-request! $ Some $ {}
              :port $ :port $ .unwrap-or @*configs schema/default-config
          :examples $ []
          :schema $ quote $ Fn (-> node/NodeServerHost) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (println |Reloaded.)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io)
        'respond-with-file! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn respond-with-file! (mock-path pathname code delay cors-header send!)
            fs/access mock-path $ fn (err)
              hint-fn $ Fn (JsNullish JsObject) (-> Unit) (:features :js-ffi)
              if (js-present? err)
                do (println "|Need file" mock-path)
                  send! $ FileReply :code 404 :message "|Unknown request" :headers (.merge cors-header schema/html-header) :body $ str mock-path "| not found"
                do
                  println $ .gray (chalk-host) (str |sending "| " mock-path "| to " pathname)
                  delay! delay $ fn ()
                    fs/readFile mock-path |utf8 $ fn (err content)
                      hint-fn $ Fn (JsNullish JsObject) (JsNullish String) (-> Unit) (:features :io :js-ffi)
                      match
                        try-js $ decode-map-as
                          js/JSON.stringify
                            .parse (js-cast JSON5 'app.config/Json5ParserHost)
                              .unwrap-or (js-nullish->option content) |
                            , nil 2
                          , String
                        (:ok body)
                          send! $ FileReply :code code :message |OK :headers (.merge cors-header schema/json-header) :body body
                        (:err e)
                          do (shared/console-error! e)
                            let
                                body $ decode-map-as
                                  js/JSON.stringify
                                    js-object (:message |Error) (:msg e) (:error e)
                                    , nil 2
                                  , String
                              send! $ FileReply :code 500 :message |Error :headers (.merge cors-header schema/json-header) :body body
                    , &unit
              , &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn String String Number Number (Map Tag String)
            Fn FileReply $ -> Unit
            -> Unit
            :features :io :js-ffi
        'try-file-method $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-file-method (filename code delay)
            let
                status-opt $ match code
                  (:number n) (Some n)
                  (:nil) (Some 200)
                  (:bool b)
                    if b None $ Some 200
                  _ None
                timeout-opt $ match delay
                  (:number n) (Some n)
                  (:nil) (Some 0)
                  (:bool b)
                    if b None $ Some 0
                  _ None
              match status-opt
                (:none) None
                (:some status)
                  match timeout-opt
                    (:none) None
                    (:some timeout)
                      Some $ FileMethod :path filename :code status :delay timeout
          :examples $ []
          :schema $ quote $ Fn String EdnValue EdnValue
            -> $ Option FileMethod
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require (skir.core :as skir) (|node:fs :as fs) (|chalk :default chalk)
            app.util :refer $ file? split-path delay!
            app.schema :as schema
            app.path :refer $ find-match-rule list-paths
            app.config :refer $ *configs load-config! chalk-host
            |http-proxy :default http-proxy
            |json5 :default JSON5
            js-ffi.node :as node
            js-ffi.shared :as shared
    'app.path $ %{} 'FileEntry
      :defs $ {}
        'PathChoice $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct PathChoice (:path String)
            :methods $ List String
          :examples $ []
          :schema $ quote StructDef
        'RegExpHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait RegExpHost
            .test $ Fn app.path/RegExpHost String $ -> Bool
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'RouteMatch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum RouteMatch (:found app.schema/Route)
            :missing (List String) (List String)
          :examples $ []
          :schema $ quote EnumDef
        'find-match-rule $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn find-match-rule (segments rules)
            loop
                candidates rules
              match (destruct-list candidates)
                (:none)
                  RouteMatch :missing segments $ map rules $ fn (rule) (:path rule)
                (:some rule more)
                  let
                      rule-path $ :path rule
                    match
                      match-path segments $ split-path rule-path
                      (:none) (recur more)
                      (:some remaining)
                        if (empty? remaining) (RouteMatch :found rule)
                          find-match-rule remaining $ :children rule
          :examples $ []
          :schema $ quote $ Fn (List String) (List app.schema/Route) (-> RouteMatch)
        'letter-number-pattern $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn letter-number-pattern ()
            js-cast (calcit.js/new js/RegExp |\{[\w\d\-]+\}) 'app.path/RegExpHost
          :examples $ []
          :schema $ quote $ Fn (-> RegExpHost) (:features :js-ffi)
        'list-paths $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn list-paths (routes)
            -> routes $ mapcat $ fn (rule)
              hint-fn $ Fn app.schema/Route $ -> (List PathChoice)
              let
                  path $ :path rule
                  methods $ &set:to-list $ exclude
                    keys $ :raw rule
                    , |path |next
                concat
                  [] $ PathChoice :path path :methods methods
                  map
                    list-paths $ :children rule
                    fn (child)
                      hint-fn $ Fn PathChoice $ -> PathChoice
                      struct-with child $ :path $ str path |/ (:path child)
          :examples $ []
          :schema $ quote $ Fn (List app.schema/Route)
            -> $ List PathChoice
        'match-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn match-path (segments rule-path)
            if (empty? rule-path) (Some segments)
              let
                  segment $ .unwrap-or (first segments) |
                  rule-segment $ .unwrap-or (first rule-path) |
                cond
                    empty? segments
                    , None
                  (= segment rule-segment)
                    recur (rest segments) (rest rule-path)
                  (or (starts-with? rule-segment |:) (.test (letter-number-pattern) rule-segment))
                    recur (rest segments) (rest rule-path)
                  true None
          :examples $ []
          :schema $ quote $ Fn (List String) (List String)
            -> $ Option $ List String
            :features :js-ffi
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.path
          :require $ app.util :refer $ split-path
    'app.router $ %{} 'FileEntry
      :defs $ {}
        'check-keys! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn check-keys! (data allowed)
            let
                extra $ difference (keys data) allowed
              when-not (empty? extra) (eprintln "|Unknown configuration keys:" extra)
            , &unit
          :examples $ []
          :schema $ quote $ Fn (Map String T) (Set String) (-> Unit) (:generics T) (:features :io)
        'check-method! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn check-method! (value)
            match value
              (:nil) (Result :ok &unit)
              (:map _)
                match (edn-map->string-map value)
                  (:err e)
                    Result :err $ str e
                  (:ok data)
                    do
                      check-keys! data $ #{} |type |file |code |delay
                      let
                          type-ok $ match (get data |type)
                            (:some item)
                              match item
                                (:tag s) (= s |file)
                                (:string s)
                                  or (= s |file) (= s |:file)
                                _ false
                            (:none) false
                          file-ok $ match (get data |file)
                            (:some item)
                              match item
                                (:string _) true
                                _ false
                            (:none) false
                          code-ok $ match (get data |code)
                            (:none) true
                            (:some item)
                              match item
                                (:nil) true
                                (:number _) true
                                _ false
                          delay-ok $ match (get data |delay)
                            (:none) true
                            (:some item)
                              match item
                                (:nil) true
                                (:number _) true
                                _ false
                        cond
                            not type-ok
                            Result :err "|method.type must be file"
                          (not file-ok) (Result :err "|method.file must be a string")
                          (not code-ok) (Result :err "|method.code must be a number")
                          (not delay-ok) (Result :err "|method.delay must be a number")
                          true $ Result :ok &unit
              (:list xs)
                let
                    len $ count xs
                    tag-ok $ match (nth xs 0)
                      (:some item)
                        match item
                          (:tag s) (= s |file)
                          _ false
                      (:none) false
                    code-ok $ match (nth xs 1)
                      (:some item)
                        match item
                          (:number _) true
                          _ false
                      (:none) false
                    file-ok $ match (nth xs 2)
                      (:some item)
                        match item
                          (:string _) true
                          _ false
                      (:none) false
                    delay-ok $ if (= len 4)
                      match (nth xs 3)
                        (:some item)
                          match item
                            (:number _) true
                            _ false
                        (:none) false
                      , true
                  if
                    and tag-ok
                      or (= len 3) (= len 4)
                      , code-ok file-ok delay-ok
                    Result :ok &unit
                    Result :err "|method list must contain :file tag, code, file and optional delay"
              _ $ Result :err "|method must be a Map, List or nil"
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Result Unit String
            :features :io
        'child-routes $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn child-routes (rule)
            match (get rule |next)
              (:none)
                Result :ok $ []
              (:some next-val)
                match next-val
                  (:nil)
                    Result :ok $ []
                  (:list xs)
                    .foldl xs
                      Result :ok $ []
                      fn (acc item)
                        hint-fn $ Fn
                          Result (List app.schema/Route) String
                          , EdnValue
                            -> $ Result (List app.schema/Route) String
                            :features :io
                        match acc
                          (:err e) (Result :err e)
                          (:ok out)
                            match (edn-map->string-map item)
                              (:err e) (Result :err e)
                              (:ok m)
                                match (decode-route m)
                                  (:err e) (Result :err e)
                                  (:ok r)
                                    Result :ok $ append out r
                  _ $ Result :err "|route :next must be a list"
          :examples $ []
          :schema $ quote $ Fn (Map String EdnValue)
            -> $ Result (List app.schema/Route) String
            :features :io
        'decode-config $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-config (input)
            match (edn-map->string-map input)
              (:err e)
                Result :err $ str e
              (:ok raw)
                let
                    port-res $ match (get raw |port)
                      (:none) (Result :ok 7800)
                      (:some item)
                        match item
                          (:nil) (Result :ok 7800)
                          (:number n)
                            if
                              and (.integer? n) (>= n 0) (<= n 65535)
                              Result :ok n
                              Result :err "|port must be an integer between 0 and 65535"
                          _ $ Result :err "|port must be a number"
                    fallback-res $ match (get raw |fallback-host)
                      (:none) (Result :ok |)
                      (:some item)
                        match item
                          (:nil) (Result :ok |)
                          (:string s) (Result :ok s)
                          _ $ Result :err "|fallback-host must be a string"
                    routes-res $ decode-routes-opt $ get raw |routes
                  match port-res
                    (:err e)
                      Result :err $ str e
                    (:ok port)
                      match fallback-res
                        (:err e)
                          Result :err $ str e
                        (:ok fallback)
                          match routes-res
                            (:err e)
                              Result :err $ str e
                            (:ok routes)
                              do
                                check-keys! raw $ #{} |port |fallback-host |routes
                                Result :ok $ Config :port port :fallback-host fallback :routes routes
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Result Config String
            :features :io
          :tests $ [] $ %{} 'TestEntry (:name |port-range)
            :code $ quote $ do
              .each ([] 0 7800 65535)
                fn (port)
                  match
                    decode-config $ EdnValue :map $ {}
                        EdnValue :tag |port
                        EdnValue :number port
                      (EdnValue :tag |routes)
                        EdnValue :list $ []
                    (:ok config)
                      assert= port $ :port config
                    (:err message) (raise message)
              .each ([] -1 1.5 65536)
                fn (port)
                  match
                    decode-config $ EdnValue :map $ {}
                        EdnValue :tag |port
                        EdnValue :number port
                      (EdnValue :tag |routes)
                        EdnValue :list $ []
                    (:ok config) (raise "|invalid port accepted")
                    (:err message)
                      assert= true $ .includes? message |port
        'decode-route $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-route (route)
            check-keys! route $ #{} |path |get |post |put |delete |next
            match (decode-route-methods route)
              (:err e)
                Result :err $ str e
              (:ok file-methods)
                match (get route |path)
                  (:some path-val)
                    match path-val
                      (:string path)
                        match (child-routes route)
                          (:err e)
                            Result :err $ str e
                          (:ok children)
                            Result :ok $ app.schema/Route :path path :raw route :file-methods file-methods :children children
                      _ $ Result :err "|route :path must be a string"
                  (:none) (Result :err "|route :path must be a string")
          :examples $ []
          :schema $ quote $ Fn (Map String EdnValue)
            -> $ Result app.schema/Route String
            :features :io
          :tests $ [] $ %{} 'TestEntry (:name |legacy-file-method-and-nil)
            :code $ quote $ let
                route $ .unwrap $ decode-route
                  {}
                    |path $ EdnValue :string |legacy
                    |post $ EdnValue :nil
                    |get $ EdnValue :list $ [] (EdnValue :tag |file) (EdnValue :number 202) (EdnValue :string |fixture.json)
              assert= None $ get (:file-methods route) |post
              assert=
                Some $ app.main/FileMethod :path |fixture.json :code 202 :delay 0
                get (:file-methods route) |get
            :tags $ #{} :unit
        'decode-route-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-route-list (xs)
            hint-fn $ Fn (List EdnValue)
              -> $ Result (List app.schema/Route) String
              :features :io
            .foldl xs
              Result :ok $ []
              fn (acc route-item)
                hint-fn $ Fn
                  Result (List app.schema/Route) String
                  , EdnValue
                    -> $ Result (List app.schema/Route) String
                    :features :io
                match acc
                  (:err e) (Result :err e)
                  (:ok out)
                    match (edn-map->string-map route-item)
                      (:err e) (Result :err e)
                      (:ok m)
                        match (decode-route m)
                          (:err e) (Result :err e)
                          (:ok r)
                            Result :ok $ append out r
          :examples $ []
          :schema $ quote $ Fn (List EdnValue)
            -> $ Result (List app.schema/Route) String
            :features :io
        'decode-route-methods $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-route-methods (route)
            hint-fn $ Fn (Map String EdnValue)
              -> $ Result (Map String app.main/FileMethod) String
              :features :io
            .foldl ([] |get |post |put |delete)
              Result :ok $ {}
              fn (acc key)
                hint-fn $ Fn
                  Result (Map String app.main/FileMethod) String
                  , String
                    -> $ Result (Map String app.main/FileMethod) String
                    :features :io
                match acc
                  (:err e) (Result :err e)
                  (:ok methods)
                    match (get route key)
                      (:none) (Result :ok methods)
                      (:some raw)
                        match (check-method! raw)
                          (:err e) (Result :err e)
                          (:ok _)
                            match (app.main/decode-file-method raw)
                              (:some method)
                                Result :ok $ assoc methods key method
                              (:none) (Result :ok methods)
          :examples $ []
          :schema $ quote $ Fn (Map String EdnValue)
            -> $ Result (Map String app.main/FileMethod) String
            :features :io
        'decode-routes-opt $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-routes-opt (opt)
            hint-fn $ Fn (Option EdnValue)
              -> $ Result (List app.schema/Route) String
              :features :io
            let
                xs-opt $ match opt
                  (:some item)
                    match item
                      (:list xs) (Some xs)
                      _ None
                  (:none) None
              match xs-opt
                (:some xs) (decode-route-list xs)
                (:none) (Result :err "|routes must be a list")
          :examples $ []
          :schema $ quote $ Fn (Option EdnValue)
            -> $ Result (List app.schema/Route) String
            :features :io
        'edn-map->string-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-map->string-map (value)
            match value
              (:map m)
                .foldl
                  &set:to-list $ keys m
                  Result :ok $ {}
                  fn (acc k)
                    hint-fn $ Fn
                      Result (Map String EdnValue) String
                      , EdnValue $ ->
                        Result (Map String EdnValue) String
                    match acc
                      (:err e) (Result :err e)
                      (:ok out)
                        match (get m k)
                          (:none) (Result :ok out)
                          (:some item)
                            let
                                key-res $ match k
                                  (:tag s) (Result :ok s)
                                  (:string s)
                                    Result :ok $ if
                                      and (.starts-with? s |:)
                                        > (count s) 1
                                      .slice s 1
                                      , s
                                  _ $ Result :err "|expected tag or string key in map"
                              match key-res
                                (:err e) (Result :err e)
                                (:ok norm-k)
                                  if (contains? out norm-k)
                                    Result :err $ str "|duplicate key after normalization: " norm-k
                                    Result :ok $ assoc out norm-k item
              _ $ Result :err "|expected a map"
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Result (Map String EdnValue) String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.router
          :require
            app.schema :refer $ Config
            app.util :refer $ file?
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'Config $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Config (:port Number) (:fallback-host String)
            :routes $ List app.schema/Route
          :examples $ []
          :schema $ quote StructDef
        'Route $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Route (:path String)
            :raw $ Map String EdnValue
            :children $ List app.schema/Route
            :file-methods $ Map String app.main/FileMethod
          :examples $ []
          :schema $ quote StructDef
        'default-config $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def default-config
            Config :port 7800 :fallback-host | :routes $ []
          :examples $ []
          :schema $ quote Config
        'html-header $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def html-header
            {} $ :Content-Type |text/html
          :examples $ []
          :schema $ quote $ Map Tag String
        'json-header $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def json-header
            {} $ :Content-Type |application/json
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.util $ %{} 'FileEntry
      :defs $ {}
        'delay! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn delay! (t f)
            node/set-timeout!
              fn () (f) &unit
              , t
            , &unit
          :examples $ []
          :schema $ quote $ Fn Number
            Fn $ -> Unit
            -> Unit
            :features :js-ffi
        'file? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn file? (x)
            match (try-decode-map-as x Tag)
              (:ok v) (= v :file)
              (:err _)
                match (try-decode-map-as x String)
                  (:ok v) (= v |file)
                  (:err _) false
          :examples $ []
          :schema $ quote $ Fn Input (-> Bool) (:generics Input) (:open :decode)
        'split-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn split-path (x)
            -> (split x |/)
              filter $ fn (part)
                not $ blank? part
          :examples $ []
          :schema $ quote $ Fn String
            -> $ List String
          :tests $ [] $ %{} 'TestEntry (:name |trims-empty-segments)
            :code $ quote $ do
              assert= ([] |a |b) (split-path |/a//b/)
              assert= ([]) (split-path |///)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.util
          :require $ js-ffi.node :as node
