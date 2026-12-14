
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {}
    :default $ {} (:description |) (:init-fn 'app.client/main!) (:mode :js) (:reload-fn 'app.client/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |recollect/ |respo-ui.calcit/ |ws-edn.calcit/ |cumulo-util.calcit/ |respo-message.calcit/ |cumulo-reel.calcit/ |alerts.calcit/ |respo-markdown.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
    :server $ {} (:description |) (:init-fn 'app.server/main!) (:mode :native) (:reload-fn 'app.server/reload!) (:target :native)
      :feature-policy $ {}
      :modules $ [] |recollect/ |ws-edn.calcit/ |cumulo-util.calcit/ |cumulo-reel.calcit/ |calcit-wss/ |calcit.std/
      :type-slots $ {}
  :files $ {}
    'app.client $ %{} 'FileEntry
      :defs $ {}
        '*states $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *states
            {} $ :states $ {}
              :cursor $ []
          :examples $ []
          :schema $ quote $ Ref (Map Tag respo.schema/StateValue)
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store None
          :examples $ []
          :schema $ quote $ Ref (Option schema/ClientStore)
        'connect! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect! ()
            let
                location $ browser/location-snapshot
                query $ shared/search-params->map $ shared/search-params-create (:search location)
                host $ .unwrap-or (get query |host) (:hostname location)
                port $ .unwrap-or (get query |port)
                  str $ :port config/site
                opened $ fn (event) (simulate-login!) &unit
                closed $ fn (event) (reset! *store None) (shared/console-error! "|Lost connection!") &unit
              ws-edn.client/ws-connect-typed!
                if config/dev? (str |ws:// host |: port) (str |wss:// host |/ws)
                ws-edn.client/ClientConfig :retry-base-ms None :retry-max-ms None :retry-jitter None :heartbeat-timeout-ms None :class-mapper schema/wire-classes
                ws-edn.client/ClientCallbacks :on-open (Some opened) :on-close (Some closed) :on-error None :on-data $ Some on-server-data
          :examples $ []
          :schema $ quote $ Fn (-> ws-edn.client/WsClient) (:features :io :state)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            match op
              (:states cursor state)
                reset! *states $ update-states @*states cursor state
              (:effect/connect) (connect!)
              _ $ ws-send! op
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            render-app!
            connect!
            add-watch! *store :changes $ fn (store prev)
              hint-fn $ Fn (Option schema/ClientStore) (Option schema/ClientStore) (-> Unit)
              render-app!
            add-watch! *states :changes $ fn (states prev)
              hint-fn $ Fn (Map Tag respo.schema/StateValue) (Map Tag respo.schema/StateValue) (-> Unit)
              render-app!
            println "|App started!"
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn mount-target ()
            narrow-element $ .unwrap $ browser/query-selector |.app
          :examples $ []
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'on-server-data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-server-data (data)
            match (schema/decode-server-packet data)
              (:err detail) (eprintln "|Rejected server packet:" detail)
              (:ok packet)
                match packet $
                  :patch changes
                  match (schema/apply-store-patch @*store changes)
                    (:ok value)
                      reset! *store $ Some value
                    (:err detail) (eprintln "|Rejected store patch:" detail)
            , &unit
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Unit) (:features :io :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            if
              .none? $ nil->option client-errors
              do
                let
                    show-hud! $ js-cast hud! $ Fn String (JsNullish JsObject) (-> Unit)
                  show-hud! |inactive nil
                remove-watch! *store :changes
                remove-watch! *states :changes
                clear-cache!
                render-app!
                add-watch! *store :changes $ fn (store prev)
                  hint-fn $ Fn (Option schema/ClientStore) (Option schema/ClientStore) (-> Unit)
                  render-app!
                add-watch! *states :changes $ fn (states prev)
                  hint-fn $ Fn (Map Tag respo.schema/StateValue) (Map Tag respo.schema/StateValue) (-> Unit)
                  render-app!
                println "|Code updated!"
              let
                  show-err! $ js-cast hud! $ Fn String (JsNullish JsObject) (-> Unit)
                show-err! |error client-errors
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render-with! (mount-target)
              fn () $ let
                  root-states $ match (get @*states :states)
                    (:some v)
                      match v
                        (Map m) m
                        _ $ {}
                    (:none) ({})
                comp-container root-states @*store
              , dispatch!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'simulate-login! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn simulate-login! ()
            match
              browser/storage-get $ :storage-key config/site
              (:none) (println "|Found no storage.")
              (:some raw)
                match (schema/parse-auth raw)
                  (:err detail) (shared/console-error! detail)
                  (:ok auth)
                    match auth $
                      :auth username password
                      ws-send! $ schema/Op :user/log-in username password
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.client
          :require
            respo.core :refer $ render-with! clear-cache!
            respo.cursor :refer $ update-states
            app.comp.container :refer $ comp-container
            app.schema :as schema
            app.config :as config
            ws-edn.client :refer $ ws-connect! ws-send!
            |bottom-tip :default hud!
            |./calcit.build-errors :default client-errors
            js-ffi.browser :as browser
            js-ffi.shared :as shared
            respo.ffi.browser :refer $ narrow-element
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-add-log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-add-log (states issue-id)
            let
                add-plugin $ use-prompt (>> states :prompt)
                  {} (:text "|New log or new comment:") (:multiline? true)
              div
                {} $ :style $ {} (:padding "|4px 8px") (:font-family ui/font-fancy)
                <> |Logs
                a $ {} (:inner-text |Add) (:style ui/link)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op $ -> Unit
                      -> Unit
                    .show add-plugin d! $ fn (text)
                      hint-fn $ Fn String $ -> Unit
                      when
                        not $ blank? text
                        d! $ schema/Op :issue/add-log $ schema/AddLog :issue-id issue-id :content text
                      , &unit
                    , &unit
                .render add-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/States String (-> respo.schema/Component) (:features :io :state)
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (states connection)
            match connection
              (:none)
                div ({}) (comp-offline)
              (:some store)
                let
                    page $ :data $ :router store
                    messages $ filter-map-kv
                      :messages $ :session store
                      fn (id message)
                        hint-fn $ Fn String schema/Message $ ->
                          MapEntryDecision String $ Map Tag String
                        MapEntryDecision :keep id $ {}
                          :id $ :id message
                          :text $ :text message
                  div
                    {} $ :style $ merge ui/global ui/fullscreen ui/column
                      {} $ :background-color $ hsl 0 0 96
                    comp-navigation (:logged-in? store) (:count store)
                    div
                      {} $ :style ui/expand
                      div
                        {} $ :style $ merge ui/expand
                          {} (:max-width 960) (:margin :auto)
                        if (:logged-in? store)
                          match page
                            (:home issues)
                              div
                                {} $ :style $ merge ui/expand
                                  {} $ :padding |8px
                                comp-issues-list (>> states :list) issues
                                space-y 100
                            (:archived issues)
                              div
                                {} $ :style $ merge ui/expand
                                  {} $ :padding |8px
                                comp-archived-list issues
                                space-y 100
                            (:issue selection)
                              div
                                {} $ :style $ merge ui/expand ({})
                                match selection
                                  (:some issue)
                                    div ({})
                                      comp-issue-page
                                        >> states $ :id issue
                                        , issue
                                  (:none) (<> "|Issue not found")
                                space-y 100
                            (:profile members)
                              div ({})
                                comp-profile (:user store) members
                            (:unknown)
                              <> $ str $ :name (:router store)
                          div ({})
                            comp-login $ >> states :login
                    comp-status-color $ :color store
                    if dev?
                      Some $ comp-inspect |Store store $ {} (:bottom 0) (:left 0) (:max-width |100%)
                      , None
                    comp-messages messages ({})
                      fn (info d!)
                        hint-fn $ Fn (Map Tag respo-message.schema/MessageField)
                          Fn *dispatch-op $ -> Unit
                          -> Unit
                        d! $ schema/Op :session/remove-message $ match
                          .unwrap $ get info :id
                          (String id) id
                          _ $ raise "|Expected string message id"
                    if dev?
                      Some $ comp-reel (:reel-length store) ({})
                      , None
          :examples $ []
          :schema $ quote $ Fn (Map respo.schema/StateValue respo.schema/StateValue) (Option schema/ClientStore) (-> respo.schema/Component) (:features :io :js-ffi :state)
        'comp-issue-page $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-issue-page (states issue)
            let
                content-plugin $ use-prompt (>> states :content)
                  {} (:text |Topic:)
                    :initial $ :content issue
                desc-plugin $ use-prompt (>> states :desc)
                  {} (:text "|Some details")
                    :initial $ :desc issue
                    :multiline? true
                logs $ :logs issue
                log-ids $ .sort-by
                  .to-list $ keys logs
                  fn (id)
                    hint-fn $ Fn String $ -> Number
                    negate $ :created-time $ .unwrap (get logs id)
              div
                {} $ :style $ {} (:padding "|16px 0px")
                div
                  {} $ :style $ {} (:padding "|8px 8px") (:background-color :white)
                  div ({})
                    <> (:content issue)
                      {} $ :font-weight :bold
                    space-x 16
                    a $ {} (:style ui/link) (:inner-text |Edit)
                      :on-click $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op $ -> Unit
                          -> Unit
                        .show content-plugin d! $ fn (text)
                          hint-fn $ Fn String $ -> Unit
                          when
                            not $ blank? text
                            d! $ schema/Op :issue/update $ schema/IssueEdit :id (:id issue) :content (Some text) :desc None
                          , &unit
                        , &unit
                  div ({})
                    comp-solved-tag $ :solved? issue
                    space-x 8
                    a $ {} (:inner-text |Toggle)
                      :style $ merge ui/link $ {} (:user-select :none)
                      :on-click $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op $ -> Unit
                          -> Unit
                        d! $ schema/Op :issue/toggle-solved $ :id issue
                  div ({})
                    <> $ str "|Desc: " $ :desc issue
                    space-x 16
                    a $ {}
                      :style $ merge ui/link $ {} (:user-select :none)
                      :inner-text |Edit
                      :on-click $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op $ -> Unit
                          -> Unit
                        .show desc-plugin d! $ fn (text)
                          hint-fn $ Fn String $ -> Unit
                          when
                            not $ blank? text
                            d! $ schema/Op :issue/update $ schema/IssueEdit :id (:id issue) :content None :desc (Some text)
                          , &unit
                        , &unit
                comp-add-log (>> states :add-log) (:id issue)
                if (empty? logs)
                  div
                    {} $ :style $ {} (:padding "|0px 8px")
                      :color $ hsl 0 0 60
                      :font-style :italic
                    <> |Empty
                  div ({})
                    keyed-> ({})
                      map log-ids $ fn (id)
                        hint-fn $ Fn String $ -> respo.schema/ChildPair
                        keyed-component id $ comp-log (>> states id) (:id issue)
                          .unwrap $ get logs id
                .render content-plugin
                .render desc-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/States schema/Issue (-> respo.schema/Component) (:features :io :state)
        'comp-log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-log (states issue-id log)
            let
                content-plugin $ use-prompt (>> states :edit)
                  {} (:title |demo)
                    :initial $ :content log
                    :multiline? true
              div
                {} $ :style $ {}
                  :border-bottom $ str "|1px solid " $ hsl 0 0 90
                  :padding "|4px 8px"
                  :background-color :white
                  :margin-bottom 8
                div ({})
                  comp-md-block (:content log) ({})
                div
                  {} $ :style $ {}
                    :color $ hsl 0 0 80
                  comp-time $ :created-time log
                  space-x 16
                  a $ {} (:style ui/link) (:inner-text |Edit)
                    :on-click $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op $ -> Unit
                        -> Unit
                      .show content-plugin d! $ fn (text)
                        hint-fn $ Fn String $ -> Unit
                        when
                          not $ blank? text
                          d! $ schema/Op :issue/update-log $ schema/LogEdit :id (:id log) :issue-id issue-id :content text
                        , &unit
                      , &unit
                .render content-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/States String schema/Log (-> respo.schema/Component) (:features :io :state)
        'comp-offline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-offline ()
            div
              {} $ :style $ merge ui/global ui/fullscreen ui/column-dispersive
                {} $ :background-color $ :theme config/site
              div $ {} $ :style
                {} $ :height 0
              div $ {} $ :style
                {}
                  :background-image $ str "|url(" (:icon config/site) "|)"
                  :width 500
                  :height 500
                  :background-size :contain
                  :border-radius |50%
              div
                {}
                  :style $ {} (:cursor :pointer) (:line-height |32px)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op $ -> Unit
                      -> Unit
                    d! $ schema/Op :effect/connect
                <> "|No connection..." $ {} (:font-family ui/font-fancy) (:font-size 24) (:color :white)
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component) (:features :js-ffi)
        'comp-status-color $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-status-color (color)
            div $ {} $ :style
              let
                  size 24
                {} (:width size) (:height size) (:position :absolute) (:bottom 60) (:left 8) (:background-color color) (:border-radius |50%) (:opacity 0.6) (:pointer-events :none)
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Component) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> >> div span button input keyed-> keyed-component pre a
            respo.comp.inspect :refer $ comp-inspect
            respo.comp.space :refer $ space-x space-y
            app.comp.navigation :refer $ comp-navigation
            app.comp.profile :refer $ comp-profile
            app.comp.login :refer $ comp-login
            respo-message.comp.messages :refer $ comp-messages
            cumulo-reel.comp.reel :refer $ comp-reel
            app.config :refer $ dev?
            app.schema :as schema
            app.config :as config
            app.comp.issue :refer $ comp-issues-list comp-archived-list comp-solved-tag comp-time
            respo-alerts.core :refer $ use-prompt
            respo-md.comp.md :refer $ comp-md-block
    'app.comp.issue $ %{} 'FileEntry
      :defs $ {}
        'DayjsHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait DayjsHost
            .format $ Fn app.comp.issue/DayjsHost String $ -> String
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :format |format
          :schema $ quote Trait
        'comp-archived-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-archived-list (issues)
            let
                ids $ .sort-by
                  .to-list $ keys issues
                  fn (id)
                    hint-fn $ Fn String $ -> Number
                    negate $ :touched-time $ .unwrap (get issues id)
              div
                {} $ :style ui/column
                div $ {} $ :style ui/row-parted
                space-y 8
                keyed-> ({})
                  map ids $ fn (id)
                    hint-fn $ Fn String $ -> respo.schema/ChildPair
                    keyed-component id $ comp-issue $ .unwrap (get issues id)
          :examples $ []
          :schema $ quote $ Fn (Map String schema/Issue) (-> respo.schema/Component) (:features :js-ffi)
        'comp-issue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-issue (issue)
            div
              {} $ :style $ {} (:min-height 40)
                :border-bottom $ str "|1px solid " $ hsl 0 0 94
                :padding "|4px 8px"
                :margin-bottom 8
                :background-color $ hsl 0 0 100
              div
                {}
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op $ -> Unit
                      -> Unit
                    d! $ schema/Op :router/change $ struct-with schema/router (:name :issue)
                      :data $ Some $ :id issue
                  :style $ {} $ :cursor :pointer
                <> $ :content issue
              div
                {} $ :style $ {}
                  :color $ hsl 0 0 80
                comp-time $ :created-time issue
                space-x 16
                comp-solved-tag $ :solved? issue
          :examples $ []
          :schema $ quote $ Fn schema/Issue (-> respo.schema/Component) (:features :js-ffi)
        'comp-issues-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-issues-list (states issues)
            let
                add-plugin $ use-prompt (>> states :prompt)
                  {} $ :text "|New topic name:"
                ids $ .sort-by
                  .to-list $ keys issues
                  fn (id)
                    hint-fn $ Fn String $ -> Number
                    negate $ :touched-time $ .unwrap (get issues id)
              div
                {} $ :style ui/column
                div
                  {} $ :style ui/row-parted
                  button $ {} (:inner-text "|New Topic") (:style ui/button)
                    :on-click $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op $ -> Unit
                        -> Unit
                      .show add-plugin d! $ fn (text)
                        hint-fn $ Fn String $ -> Unit
                        when
                          not $ blank? text
                          d! $ schema/Op :issue/add text
                        , &unit
                      , &unit
                  span $ {}
                space-y 8
                keyed-> ({})
                  map ids $ fn (id)
                    hint-fn $ Fn String $ -> respo.schema/ChildPair
                    keyed-component id $ comp-issue $ .unwrap (get issues id)
                .render add-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (Map String schema/Issue) (-> respo.schema/Component) (:features :io :state)
        'comp-solved-tag $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-solved-tag (solved?)
            div
              {} $ :style $ {} (:display :inline-block)
                :background-color $ if solved? (hsl 200 80 70) (hsl 140 80 80)
                :color $ hsl 0 0 100
                :font-size 10
                :padding "|0 8px"
                :border-radius 6
                :line-height |18px
              <> $ if solved? |Solved |Open
          :examples $ []
          :schema $ quote $ Fn Bool (-> respo.schema/Component) (:features :js-ffi)
        'comp-time $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-time (timestamp)
            span
              {} $ :style $ {} (:font-family ui/font-fancy)
              <> $ format-time timestamp "|MM-DD HH:mm"
          :examples $ []
          :schema $ quote $ Fn Number (-> respo.schema/Component) (:features :js-ffi)
        'format-time $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-time (timestamp pattern)
            let
                dayjs-fn $ js-cast dayjs $ Fn Number (-> app.comp.issue/DayjsHost)
                value $ dayjs-fn timestamp
              value .format pattern
          :examples $ []
          :schema $ quote $ Fn Number String (-> String) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.issue
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> >> div span button input pre keyed-> keyed-component a
            respo.comp.space :refer $ space-x space-y
            app.schema :as schema
            app.config :as config
            |dayjs :default dayjs
            respo-alerts.core :refer $ use-prompt
    'app.comp.login $ %{} 'FileEntry
      :defs $ {}
        'comp-login $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-login (states)
            let
                cursor $ match (get states :cursor)
                  (:some raw)
                    decode-map-as raw $ List respo.schema/CoordKey
                  (:none) ([])
                state $ match (get states :data)
                  (:some raw) (decode-map-as raw app.schema/LoginState)
                  (:none) initial-state
              div
                {} $ :style $ merge ui/flex ui/center
                  {} $ :padding "|20vh 0"
                div ({})
                  div
                    {} $ :style $ {}
                    div ({})
                      input $ {} (:placeholder |Username)
                        :value $ :username state
                        :style ui/input
                        :on-input $ fn (e d!)
                          hint-fn $ Fn respo.schema/RespoEvent
                            Fn *dispatch-op $ -> Unit
                            -> Unit
                          d! $ schema/Op :states cursor $ struct-with state
                            :username $ respo.core/event-value e
                    space-y 8
                    div ({})
                      input $ {} (:placeholder |Password)
                        :value $ :password state
                        :style ui/input
                        :on-input $ fn (e d!)
                          hint-fn $ Fn respo.schema/RespoEvent
                            Fn *dispatch-op $ -> Unit
                            -> Unit
                          d! $ schema/Op :states cursor $ struct-with state
                            :password $ respo.core/event-value e
                  space-y 8
                  div
                    {} $ :style $ {} (:text-align :right)
                    span $ {} (:inner-text "|Sign up")
                      :style $ merge ui/link
                      :on-click $ on-submit (:username state) (:password state) true
                    space-x 8
                    span $ {} (:inner-text "|Log in")
                      :style $ merge ui/link
                      :on-click $ on-submit (:username state) (:password state) false
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (-> respo.schema/Component) (:features :js-ffi)
        'initial-state $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def initial-state (schema/LoginState :username | :password |)
          :examples $ []
          :schema $ quote schema/LoginState
        'on-submit $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-submit (username password signup?)
            fn (e dispatch!)
              hint-fn $ Fn respo.schema/RespoEvent
                Fn *dispatch-op $ -> Unit
                -> Unit
              dispatch! $ if signup? (schema/Op :user/sign-up username password) (schema/Op :user/log-in username password)
              browser/storage-set! (:storage-key config/site)
                format-cirru-edn $ schema/Auth :auth username password
          :examples $ []
          :schema $ quote $ Fn String String Bool
            -> $ Fn respo.schema/RespoEvent
              Fn *dispatch-op $ -> Unit
              -> Unit
            :features :js-ffi
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.login
          :require
            respo.core :refer $ defcomp <> div input button span
            respo.comp.space :refer $ space-x space-y
            respo.comp.inspect :refer $ comp-inspect
            respo-ui.core :as ui
            app.schema :as schema
            app.config :as config
            js-ffi.browser :as browser
    'app.comp.navigation $ %{} 'FileEntry
      :defs $ {}
        'comp-navigation $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-navigation (logged-in? count-members)
            div
              {} $ :style $ merge ui/row-middle
                {} (:height 48) (:justify-content :space-between) (:padding "|0 16px") (:font-size 16)
                  :border-bottom $ str "|1px solid " $ hsl 0 0 0 0.1
                  :font-family ui/font-fancy
                  :background-color "|hsl(2deg 76% 36%)"
                  :color :white
              div
                {} $ :style $ merge ui/expand ui/row-parted
                  {} (:max-width 960) (:margin :auto)
                div
                  {} $ :style ui/row-middle
                  div
                    {}
                      :on-click $ on-navigate :home
                      :style $ {} (:cursor :pointer) (:user-select :none)
                    <> $ :title config/site
                  space-x 32
                  div
                    {}
                      :on-click $ on-navigate :archived
                      :style $ {} (:cursor :pointer) (:font-size 13) (:user-select :none)
                    <> |Archived
                div
                  {}
                    :style $ {} $ :cursor |pointer
                    :on-click $ on-navigate :profile
                  <> $ if logged-in? |Me |Guest
                  space-x 8
                  <> $ str count-members
          :examples $ []
          :schema $ quote $ Fn Bool Number (-> respo.schema/Component) (:features :js-ffi)
        'on-navigate $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-navigate (page)
            fn (e d!)
              hint-fn $ Fn respo.schema/RespoEvent
                Fn *dispatch-op $ -> Unit
                -> Unit
              d! $ schema/Op :router/change $ struct-with schema/router (:name page)
          :examples $ []
          :schema $ quote $ Fn Tag
            -> $ Fn respo.schema/RespoEvent
              Fn *dispatch-op $ -> Unit
              -> Unit
            :features :js-ffi
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.navigation
          :require
            respo.util.format :refer $ hsl
            respo-ui.core :as ui
            respo.comp.space :refer $ space-x space-y
            respo.core :refer $ defcomp <> >> a span div
            app.config :as config
            respo-alerts.core :refer $ use-prompt
            app.schema :as schema
    'app.comp.profile $ %{} 'FileEntry
      :defs $ {} $ 'comp-profile
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-profile (user members)
            div
              {} $ :style $ merge ui/flex
                {} $ :padding 16
              div
                {} $ :style $ {} (:font-family ui/font-fancy) (:font-size 32) (:font-weight 100)
                <> $ str "|Hello! " $ match user
                  (:some account) (:name account)
                  (:none) |Guest
              space-y 16
              div
                {} $ :style ui/row
                <> |Members:
                space-x 8
                keyed->
                  {} $ :style ui/row
                  map
                    .to-list $ keys members
                    fn (k)
                      hint-fn $ Fn Number $ -> respo.schema/ChildPair
                      let
                          username $ .unwrap $ get members k
                        keyed-element k $ div
                          {} $ :style $ {} (:padding "|0 8px")
                            :border $ str "|1px solid " $ hsl 0 0 80
                            :border-radius |16px
                            :margin "|0 4px"
                          <> $ .unwrap-or username |Guest
              space-y 48
              div ({})
                button
                  {}
                    :style $ merge ui/button
                    :on-click $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op $ -> Unit
                        -> Unit
                      browser/location-replace! $ str
                        :origin $ browser/location-snapshot
                        , |?time= $ shared/now-ms
                  <> |Refresh
                space-x 8
                button
                  {}
                    :style $ merge ui/button $ {} (:color :red) (:border-color :red)
                    :on-click $ fn (e dispatch!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op $ -> Unit
                        -> Unit
                      dispatch! $ schema/Op :user/log-out
                      browser/storage-remove! $ :storage-key config/site
                  <> "|Log out"
          :examples $ []
          :schema $ quote $ Fn (Option schema/UserView)
            Map Number $ Option String
            -> respo.schema/Component
            :features :js-ffi
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.profile
          :require
            respo.util.format :refer $ hsl
            app.schema :as schema
            respo-ui.core :as ui
            respo.core :refer $ defcomp keyed-> keyed-element <> span div button
            respo.comp.space :refer $ space-x space-y
            app.config :as config
            js-ffi.browser :as browser
            js-ffi.shared :as shared
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'Site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Site (:port Number) (:title String) (:icon String) (:theme String) (:storage-key String) (:storage-file String)
          :examples $ []
          :schema $ quote StructDef
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            Site :port 11028 :title "|Walnut log" :icon |https://cdn.tiye.me/logo/walnut.jpeg :theme "|hsl(2deg 76% 36%)" :storage-key |walnut-log :storage-file |storage.cirru
          :examples $ []
          :schema $ quote Site
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'AddLog $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct AddLog (:issue-id String) (:content String)
          :examples $ []
          :schema $ quote StructDef
        'Auth $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Auth (:auth String String)
          :examples $ []
          :schema $ quote EnumDef
        'ClientStore $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ClientStore (:logged-in? Bool) (:session app.schema/Session)
            :user $ Option app.schema/UserView
            :router app.schema/RouterView
            :count Number
            :color String
            :reel-length Number
          :examples $ []
          :schema $ quote StructDef
        'Db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Db
            :sessions $ Map Number app.schema/Session
            :users $ Map String app.schema/User
            :issues $ Map String app.schema/Issue
          :examples $ []
          :schema $ quote StructDef
        'Issue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Issue (:id String) (:content String)
            :author-id $ Option String
            :created-time Number
            :touched-time Number
            :desc String
            :solved? Bool
            :logs $ Map String app.schema/Log
          :examples $ []
          :schema $ quote StructDef
        'IssueEdit $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct IssueEdit (:id String)
            :content $ Option String
            :desc $ Option String
          :examples $ []
          :schema $ quote StructDef
        'Log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Log (:id String) (:content String)
            :user-id $ Option String
            :created-time Number
            :solution? Bool
          :examples $ []
          :schema $ quote StructDef
        'LogEdit $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct LogEdit (:issue-id String) (:id String) (:content String)
          :examples $ []
          :schema $ quote StructDef
        'LogRef $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct LogRef (:issue-id String) (:id String)
          :examples $ []
          :schema $ quote StructDef
        'LoginState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct LoginState (:username String) (:password String)
          :examples $ []
          :schema $ quote StructDef
          :tests $ [] $ %{} 'TestEntry (:name |nominal-ui-state)
            :code $ quote $ assert= (LoginState :username |tester :password |password)
              decode-map-as
                {} (:username |tester) (:password |password)
                , app.schema/LoginState
        'Message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Message (:id String) (:text String)
          :examples $ []
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) app.schema/StateValue
            :effect/connect
            :session/connect
            :session/disconnect
            :session/remove-message String
            :user/log-in String String
            :user/sign-up String String
            :user/log-out
            :router/change app.schema/Router
            :issue/add String
            :issue/del String
            :issue/update app.schema/IssueEdit
            :issue/toggle-solved String
            :issue/touch String
            :issue/add-log app.schema/AddLog
            :issue/update-log app.schema/LogEdit
            :issue/del-log app.schema/LogRef
            :effect/persist
            :reel/reset
            :reel/merge
          :examples $ []
          :schema $ quote EnumDef
        'Page $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Page
            :home $ Map String app.schema/Issue
            :archived $ Map String app.schema/Issue
            :issue $ Option app.schema/Issue
            :profile $ Map Number $ Option String
            :unknown
          :examples $ []
          :schema $ quote EnumDef
        'Router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Router (:name Tag)
            :title $ Option String
            :data $ Option String
            :router $ Option app.schema/Router
          :examples $ []
          :schema $ quote StructDef
        'RouterView $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct RouterView (:name Tag)
            :title $ Option String
            :data app.schema/Page
            :router $ Option app.schema/Router
          :examples $ []
          :schema $ quote StructDef
        'ServerPacket $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum ServerPacket
            :patch $ List edn-diff/TwigChange
          :examples $ []
          :schema $ quote EnumDef
          :tests $ [] $ %{} 'TestEntry (:name |roundtrips-projected-patch-payload)
            :code $ quote $ let
                connected $ app.updater/updater database (Op :session/connect) 1 |c1 0
                registered $ app.updater/updater connected (Op :user/sign-up |demo |pw) 1 |u1 1
                duplicate $ app.updater/updater registered (Op :user/sign-up |demo |pw) 1 |m1 2
                added $ app.updater/updater duplicate (Op :issue/add |question) 1 |i1 3
                logged $ app.updater/updater added
                  Op :issue/add-log $ AddLog :issue-id |i1 :content |answer
                  , 1 |l1 4
                session $ .unwrap $ get (:sessions logged) 1
                view $ app.twig.container/twig-container logged session 0
                receive $ fn (base frame)
                  hint-fn $ Fn (Option ClientStore) String $ -> (Result ClientStore String)
                  match (edn:parse frame)
                    (:err detail) (Result :err detail)
                    (:ok edn-val)
                      match (decode-server-packet edn-val)
                        (:err detail) (Result :err detail)
                        (:ok decoded)
                          match decoded $
                            :patch changes
                            apply-store-patch base changes
                initial $ edn-diff/format-patch-frame $ edn-diff/diff-twig-val (encode-optional-store-twig None)
                  encode-optional-store-twig $ Some view
                next $ struct-with view (:color |green) (:reel-length 1)
                  :router $ struct-with (:router view) (:name :profile)
                    :data $ Page :profile $ {}
                      1 $ Some |demo
                delta $ edn-diff/format-patch-frame $ edn-diff/diff-twig-val
                  encode-optional-store-twig $ Some view
                  encode-optional-store-twig $ Some next
              assert= (Result :ok view) (receive None initial)
              assert= (Result :ok next)
                receive (Some view) delta
            :tags $ #{} :server
        'Session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Session
            :id $ Option Number
            :user-id $ Option String
            :nickname $ Option String
            :router app.schema/Router
            :messages $ Map String app.schema/Message
          :examples $ []
          :schema $ quote StructDef
        'StateValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion StateValue Bool Number String Tag app.schema/LoginState (List StateValue) (Map respo.schema/CoordKey StateValue)
          :examples $ []
          :schema $ quote UnionDef
        'UiAction $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum UiAction
            :states (List respo.schema/CoordKey) app.schema/StateValue
            :effect/connect
            :remote app.schema/Op
          :examples $ []
          :schema $ quote EnumDef
        'User $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct User (:id String) (:name String) (:password String)
            :nickname $ Option String
            :avatar $ Option String
          :examples $ []
          :schema $ quote StructDef
        'UserView $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct UserView (:id String) (:name String)
            :nickname $ Option String
            :avatar $ Option String
          :examples $ []
          :schema $ quote StructDef
        'apply-store-patch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn apply-store-patch (store changes)
            let
                old-twig $ encode-optional-store-twig store
              match (edn-diff/try-patch-twig-val old-twig changes)
                (:err detail)
                  Result :err $ edn-diff/twig-patch-error-message detail
                (:ok next-twig) (decode-twig-store next-twig)
          :examples $ []
          :schema $ quote $ Fn (Option ClientStore) (List edn-diff/TwigChange)
            -> $ Result ClientStore String
        'client-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def client-store
            ClientStore :logged-in? false :session session :user None :router
              RouterView :name :home :title None :data
                Page :home $ {}
                , :router None
              , :count 0 :color | :reel-length 0
          :examples $ []
          :schema $ quote ClientStore
        'database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def database
            Db :sessions ({}) :users ({}) :issues $ {}
          :examples $ []
          :schema $ quote Db
        'decode-edn-user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-edn-user (v)
            match (edn-diff/edn->twig-val v)
              (:err e) (Result :err e)
              (:ok tv)
                match tv
                  (:map entries)
                    let
                        id-res $ match (twig-get-field entries |id)
                          (:err e) (Result :err e)
                          (:ok x) (twig-str x)
                        name-res $ match (twig-get-field entries |name)
                          (:err e) (Result :err e)
                          (:ok x) (twig-str x)
                        pw-res $ match (twig-get-field entries |password)
                          (:err e) (Result :err e)
                          (:ok x)
                            match (twig-str x)
                              (:ok s) (Result :ok s)
                              (:err _) (Result :err "|Expected string for :password")
                        nick-res $ match
                          edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |nickname
                          (:none) (Result :ok None)
                          (:some x) (twig-opt-str-decode x)
                        av-res $ match
                          edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |avatar
                          (:none) (Result :ok None)
                          (:some x) (twig-opt-str-decode x)
                      match id-res
                        (:err e) (Result :err e)
                        (:ok id)
                          match name-res
                            (:err e) (Result :err e)
                            (:ok name)
                              match pw-res
                                (:err e) (Result :err e)
                                (:ok pw)
                                  match nick-res
                                    (:err e) (Result :err e)
                                    (:ok nick)
                                      match av-res
                                        (:err e) (Result :err e)
                                        (:ok av)
                                          Result :ok $ User :id id :name name :password pw :nickname nick :avatar av
                  _ $ Result :err "|Expected map for User"
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Result User String
        'decode-server-packet $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-server-packet (value)
            match value
              (:list items)
                if
                  = 2 $ count items
                  match (&list:nth items 0)
                    (:tag k)
                      if (= k |patch)
                        match (&list:nth items 1)
                          (:list change-nodes)
                            match (edn-diff/edn->twig-changes change-nodes)
                              (:ok changes)
                                Result :ok $ ServerPacket :patch changes
                              (:err detail) (Result :err detail)
                          _ $ Result :err "|Expected list of patch changes"
                        Result :err "|Unknown server packet list tag"
                    _ $ Result :err "|Expected tag at server packet list head"
                  Result :err "|Expected 2-element server packet list"
              _ $ Result :err "|Expected patch frame for ServerPacket"
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Result ServerPacket String
        'decode-twig-issue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-issue (v)
            match v
              (:map entries)
                let
                    id-res $ match (twig-get-field entries |id)
                      (:err e) (Result :err e)
                      (:ok x) (twig-str x)
                    content-res $ match (twig-get-field entries |content)
                      (:err e) (Result :err e)
                      (:ok x) (twig-str x)
                    aid-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |author-id
                      (:none) (Result :ok None)
                      (:some x) (twig-opt-str-decode x)
                    ct-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |created-time
                      (:none) (Result :ok 0)
                      (:some x) (twig-num x)
                    tt-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |touched-time
                      (:none) (Result :ok 0)
                      (:some x) (twig-num x)
                    desc-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |desc
                      (:none) (Result :ok |)
                      (:some x) (twig-str x)
                    sol-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |solved?
                      (:none) (Result :ok false)
                      (:some x) (twig-bool x)
                    logs-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |logs
                      (:none)
                        Result :ok $ {}
                      (:some x) (decode-twig-logs x)
                  match id-res
                    (:err e) (Result :err e)
                    (:ok id)
                      match content-res
                        (:err e) (Result :err e)
                        (:ok content)
                          match aid-res
                            (:err e) (Result :err e)
                            (:ok aid)
                              match ct-res
                                (:err e) (Result :err e)
                                (:ok ct)
                                  match tt-res
                                    (:err e) (Result :err e)
                                    (:ok tt)
                                      match desc-res
                                        (:err e) (Result :err e)
                                        (:ok desc)
                                          match sol-res
                                            (:err e) (Result :err e)
                                            (:ok sol)
                                              match logs-res
                                                (:err e) (Result :err e)
                                                (:ok logs)
                                                  Result :ok $ Issue :id id :content content :author-id aid :created-time ct :touched-time tt :desc desc :solved? sol :logs logs
              _ $ Result :err "|Expected map for Issue"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Issue String
        'decode-twig-issues $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-issues (v)
            match v
              (:map entries)
                foldl entries
                  Result :ok $ {}
                  fn (acc-res entry)
                    match acc-res
                      (:err e) (Result :err e)
                      (:ok acc)
                        match (:key entry)
                          (:string k)
                            match
                              decode-twig-issue $ :val entry
                              (:err e) (Result :err e)
                              (:ok it)
                                Result :ok $ assoc acc k it
                          _ $ Result :err "|Expected string key in issues"
              _ $ Result :err "|Expected map for issues"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result (Map String Issue) String
        'decode-twig-log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-log (v)
            match v
              (:map entries)
                let
                    id-res $ match (twig-get-field entries |id)
                      (:err e) (Result :err e)
                      (:ok x) (twig-str x)
                    content-res $ match (twig-get-field entries |content)
                      (:err e) (Result :err e)
                      (:ok x) (twig-str x)
                    uid-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |user-id
                      (:none) (Result :ok None)
                      (:some x) (twig-opt-str-decode x)
                    ct-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |created-time
                      (:none) (Result :ok 0)
                      (:some x) (twig-num x)
                    sol-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |solution?
                      (:none) (Result :ok false)
                      (:some x) (twig-bool x)
                  match id-res
                    (:err e) (Result :err e)
                    (:ok id)
                      match content-res
                        (:err e) (Result :err e)
                        (:ok content)
                          match uid-res
                            (:err e) (Result :err e)
                            (:ok uid)
                              match ct-res
                                (:err e) (Result :err e)
                                (:ok ct)
                                  match sol-res
                                    (:err e) (Result :err e)
                                    (:ok sol)
                                      Result :ok $ Log :id id :content content :user-id uid :created-time ct :solution? sol
              _ $ Result :err "|Expected map for Log"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Log String
        'decode-twig-logs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-logs (v)
            match v
              (:map entries)
                foldl entries
                  Result :ok $ {}
                  fn (acc-res entry)
                    match acc-res
                      (:err e) (Result :err e)
                      (:ok acc)
                        match (:key entry)
                          (:string k)
                            match
                              decode-twig-log $ :val entry
                              (:err e) (Result :err e)
                              (:ok l)
                                Result :ok $ assoc acc k l
                          _ $ Result :err "|Expected string key in logs"
              _ $ Result :err "|Expected map for logs"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result (Map String Log) String
        'decode-twig-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-message (v)
            match v
              (:map entries)
                match (twig-get-field entries |id)
                  (:err e) (Result :err e)
                  (:ok iv)
                    match (twig-str iv)
                      (:err e) (Result :err e)
                      (:ok id)
                        match (twig-get-field entries |text)
                          (:err e) (Result :err e)
                          (:ok tv)
                            match (twig-str tv)
                              (:err e) (Result :err e)
                              (:ok text)
                                Result :ok $ Message :id id :text text
              _ $ Result :err "|Expected map for Message"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Message String
        'decode-twig-messages $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-messages (v)
            match v
              (:map entries)
                foldl entries
                  Result :ok $ {}
                  fn (acc-res entry)
                    match acc-res
                      (:err e) (Result :err e)
                      (:ok acc)
                        match (:key entry)
                          (:string k)
                            match
                              decode-twig-message $ :val entry
                              (:err e) (Result :err e)
                              (:ok msg)
                                Result :ok $ assoc acc k msg
                          _ $ Result :err "|Expected string key in messages"
              _ $ Result :err "|Expected map for messages"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result (Map String Message) String
        'decode-twig-page $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-page (v)
            match v
              (:map entries)
                match (twig-get-field entries |kind)
                  (:err e) (Result :err e)
                  (:ok kv)
                    match kv
                      (:tag k)
                        match k
                          |home $ match (twig-get-field entries |data)
                            (:err e) (Result :err e)
                            (:ok dv)
                              match (decode-twig-issues dv)
                                (:err e) (Result :err e)
                                (:ok m)
                                  Result :ok $ Page :home m
                          |archived $ match (twig-get-field entries |data)
                            (:err e) (Result :err e)
                            (:ok dv)
                              match (decode-twig-issues dv)
                                (:err e) (Result :err e)
                                (:ok m)
                                  Result :ok $ Page :archived m
                          |issue $ match
                            edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |data
                            (:none)
                              Result :ok $ Page :issue None
                            (:some dv)
                              match dv
                                (:nil)
                                  Result :ok $ Page :issue None
                                _ $ match (decode-twig-issue dv)
                                  (:err e) (Result :err e)
                                  (:ok it)
                                    Result :ok $ Page :issue $ Some it
                          |profile $ match (twig-get-field entries |data)
                            (:err e) (Result :err e)
                            (:ok dv)
                              match dv
                                (:map pm)
                                  match
                                    foldl pm
                                      Result :ok $ {}
                                      fn (acc-res entry)
                                        match acc-res
                                          (:err e) (Result :err e)
                                          (:ok acc)
                                            match (:key entry)
                                              (:number sid)
                                                match
                                                  twig-opt-str-decode $ :val entry
                                                  (:err e) (Result :err e)
                                                  (:ok name-opt)
                                                    Result :ok $ assoc acc sid name-opt
                                              _ $ Result :err "|Expected numeric sid in profile"
                                    (:err e) (Result :err e)
                                    (:ok members)
                                      Result :ok $ Page :profile members
                                _ $ Result :err "|Expected map for profile data"
                          |unknown $ Result :ok $ Page :unknown
                          _ $ Result :err $ str "|Unknown page kind: " k
                      _ $ Result :err "|Expected tag for Page :kind"
              _ $ Result :err "|Expected map for Page"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Page String
        'decode-twig-router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-router (v)
            match v
              (:map entries)
                match (twig-get-field entries |name)
                  (:err e) (Result :err e)
                  (:ok nv)
                    match nv
                      (:tag tag-str)
                        let
                            title-res $ match
                              edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |title
                              (:none) (Result :ok None)
                              (:some tv) (twig-opt-str-decode tv)
                            data-res $ match
                              edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |data
                              (:none) (Result :ok None)
                              (:some dv) (twig-opt-str-decode dv)
                            sub-res $ match
                              edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |router
                              (:none) (Result :ok None)
                              (:some sv)
                                match sv
                                  (:nil) (Result :ok None)
                                  _ $ match (decode-twig-router sv)
                                    (:ok r)
                                      Result :ok $ Some r
                                    (:err e) (Result :err e)
                          match title-res
                            (:err e) (Result :err e)
                            (:ok title)
                              match data-res
                                (:err e) (Result :err e)
                                (:ok data)
                                  match sub-res
                                    (:err e) (Result :err e)
                                    (:ok sub)
                                      Result :ok $ Router :name (to-tag tag-str) :title title :data data :router sub
                      _ $ Result :err "|Expected tag for Router :name"
              _ $ Result :err "|Expected map for Router"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Router String
        'decode-twig-router-view $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-router-view (v)
            match v
              (:map entries)
                match (twig-get-field entries |name)
                  (:err e) (Result :err e)
                  (:ok nv)
                    match nv
                      (:tag tag-str)
                        let
                            title-res $ match
                              edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |title
                              (:none) (Result :ok None)
                              (:some tv) (twig-opt-str-decode tv)
                            data-res $ match (twig-get-field entries |data)
                              (:err e) (Result :err e)
                              (:ok dv) (decode-twig-page dv)
                            sub-res $ match
                              edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |router
                              (:none) (Result :ok None)
                              (:some sv)
                                match sv
                                  (:nil) (Result :ok None)
                                  _ $ match (decode-twig-router sv)
                                    (:ok r)
                                      Result :ok $ Some r
                                    (:err e) (Result :err e)
                          match title-res
                            (:err e) (Result :err e)
                            (:ok title)
                              match data-res
                                (:err e) (Result :err e)
                                (:ok data)
                                  match sub-res
                                    (:err e) (Result :err e)
                                    (:ok sub)
                                      Result :ok $ RouterView :name (to-tag tag-str) :title title :data data :router sub
                      _ $ Result :err "|Expected tag for RouterView :name"
              _ $ Result :err "|Expected map for RouterView"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result RouterView String
        'decode-twig-session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-session (v)
            match v
              (:map entries)
                let
                    id-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |id
                      (:none) (Result :ok None)
                      (:some iv)
                        match iv
                          (:nil) (Result :ok None)
                          (:number n)
                            Result :ok $ Some n
                          _ $ Result :err "|Expected number or nil for Session :id"
                    uid-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |user-id
                      (:none) (Result :ok None)
                      (:some tv) (twig-opt-str-decode tv)
                    nick-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |nickname
                      (:none) (Result :ok None)
                      (:some tv) (twig-opt-str-decode tv)
                    router-res $ match (twig-get-field entries |router)
                      (:err e) (Result :err e)
                      (:ok rv) (decode-twig-router rv)
                    msgs-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |messages
                      (:none)
                        Result :ok $ {}
                      (:some mv) (decode-twig-messages mv)
                  match id-res
                    (:err e) (Result :err e)
                    (:ok id)
                      match uid-res
                        (:err e) (Result :err e)
                        (:ok uid)
                          match nick-res
                            (:err e) (Result :err e)
                            (:ok nick)
                              match router-res
                                (:err e) (Result :err e)
                                (:ok r)
                                  match msgs-res
                                    (:err e) (Result :err e)
                                    (:ok msgs)
                                      Result :ok $ Session :id id :user-id uid :nickname nick :router r :messages msgs
              _ $ Result :err "|Expected map for Session"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Session String
        'decode-twig-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-store (v)
            match v
              (:map entries)
                let
                    logged-res $ match (twig-get-field entries |logged-in?)
                      (:err e) (Result :err e)
                      (:ok x) (twig-bool x)
                    sess-res $ match (twig-get-field entries |session)
                      (:err e) (Result :err e)
                      (:ok x) (decode-twig-session x)
                    user-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |user
                      (:none) (Result :ok None)
                      (:some uv)
                        match uv
                          (:nil) (Result :ok None)
                          _ $ match (decode-twig-user-view uv)
                            (:ok u)
                              Result :ok $ Some u
                            (:err e) (Result :err e)
                    router-res $ match (twig-get-field entries |router)
                      (:err e) (Result :err e)
                      (:ok x) (decode-twig-router-view x)
                    count-res $ match (twig-get-field entries |count)
                      (:err e) (Result :err e)
                      (:ok x) (twig-num x)
                    color-res $ match (twig-get-field entries |color)
                      (:err e) (Result :err e)
                      (:ok x) (twig-str x)
                    reel-res $ match (twig-get-field entries |reel-length)
                      (:err e) (Result :err e)
                      (:ok x) (twig-num x)
                  match logged-res
                    (:err e) (Result :err e)
                    (:ok logged?)
                      match sess-res
                        (:err e) (Result :err e)
                        (:ok sess)
                          match user-res
                            (:err e) (Result :err e)
                            (:ok u)
                              match router-res
                                (:err e) (Result :err e)
                                (:ok r)
                                  match count-res
                                    (:err e) (Result :err e)
                                    (:ok cnt)
                                      match color-res
                                        (:err e) (Result :err e)
                                        (:ok col)
                                          match reel-res
                                            (:err e) (Result :err e)
                                            (:ok rlen)
                                              Result :ok $ ClientStore :logged-in? logged? :session sess :user u :router r :count cnt :color col :reel-length rlen
              _ $ Result :err "|Expected map for ClientStore"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result ClientStore String
        'decode-twig-user-view $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-twig-user-view (v)
            match v
              (:map entries)
                let
                    id-res $ match (twig-get-field entries |id)
                      (:err e) (Result :err e)
                      (:ok x) (twig-str x)
                    name-res $ match (twig-get-field entries |name)
                      (:err e) (Result :err e)
                      (:ok x) (twig-str x)
                    nick-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |nickname
                      (:none) (Result :ok None)
                      (:some x) (twig-opt-str-decode x)
                    av-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |avatar
                      (:none) (Result :ok None)
                      (:some x) (twig-opt-str-decode x)
                  match id-res
                    (:err e) (Result :err e)
                    (:ok id)
                      match name-res
                        (:err e) (Result :err e)
                        (:ok name)
                          match nick-res
                            (:err e) (Result :err e)
                            (:ok nick)
                              match av-res
                                (:err e) (Result :err e)
                                (:ok av)
                                  Result :ok $ UserView :id id :name name :nickname nick :avatar av
              _ $ Result :err "|Expected map for UserView"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result UserView String
        'decode-ui-action $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-ui-action (value)
            match value
              (:states cursor state)
                match
                  try-decode-map-as cursor $ List respo.schema/CoordKey
                  (:err detail) (Result :err detail)
                  (:ok checked-cursor)
                    match (try-decode-map-as state app.schema/StateValue)
                      (:err detail) (Result :err detail)
                      (:ok checked-state)
                        Result :ok $ UiAction :states checked-cursor checked-state
              (:effect/connect)
                Result :ok $ UiAction :effect/connect
              (:user/log-in username password)
                match (try-decode-map-as username String)
                  (:err detail) (Result :err detail)
                  (:ok u)
                    match (try-decode-map-as password String)
                      (:err detail) (Result :err detail)
                      (:ok p)
                        Result :ok $ UiAction :remote $ Op :user/log-in u p
              _ $ match (try-decode-map-as value app.schema/Op)
                (:ok op)
                  Result :ok $ UiAction :remote op
                (:err detail) (Result :err detail)
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result UiAction String
            :generics Input
          :tests $ [] $ %{} 'TestEntry (:name |respo-operation-boundary)
            :code $ quote $ do
              assert=
                Result :ok $ UiAction :states ([] :login)
                  {} $ :username |tester
                decode-ui-action $ :: :states ([] :login)
                  {} $ :username |tester
              assert=
                Result :ok $ UiAction :effect/connect
                decode-ui-action $ :: :effect/connect
              assert=
                Result :ok $ UiAction :remote $ Op :user/log-in |tester |password
                decode-ui-action $ :: :user/log-in |tester |password
        'encode-issue-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-issue-twig (it)
            let
                logs-twig $ edn-diff/TwigVal :map $ map
                  &map:to-list $ :logs it
                  fn (pair)
                    edn-diff/TwigEntry :key
                      edn-diff/TwigKey :string $ &list:nth pair 0
                      , :val $ encode-log-twig $ &list:nth pair 1
              edn-diff/TwigVal :map $ []
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |id) :val $ edn-diff/TwigVal :string $ :id it
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |content) :val $ edn-diff/TwigVal :string $ :content it
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |author-id) :val $ edn-diff/twig-opt-str $ :author-id it
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |created-time) :val $ edn-diff/TwigVal :number $ :created-time it
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |touched-time) :val $ edn-diff/TwigVal :number $ :touched-time it
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |desc) :val $ edn-diff/TwigVal :string $ :desc it
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |solved?) :val $ edn-diff/TwigVal :bool $ :solved? it
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |logs) :val logs-twig
          :examples $ []
          :schema $ quote $ Fn Issue (-> edn-diff/TwigVal)
        'encode-issues-map-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-issues-map-twig (issues)
            edn-diff/TwigVal :map $ map (&map:to-list issues)
              fn (pair)
                edn-diff/TwigEntry :key
                  edn-diff/TwigKey :string $ &list:nth pair 0
                  , :val $ encode-issue-twig $ &list:nth pair 1
          :examples $ []
          :schema $ quote $ Fn (Map String Issue) (-> edn-diff/TwigVal)
        'encode-log-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-log-twig (l)
            edn-diff/TwigVal :map $ []
              edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |id) :val $ edn-diff/TwigVal :string $ :id l
              edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |content) :val $ edn-diff/TwigVal :string $ :content l
              edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |user-id) :val $ edn-diff/twig-opt-str $ :user-id l
              edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |created-time) :val $ edn-diff/TwigVal :number $ :created-time l
              edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |solution?) :val $ edn-diff/TwigVal :bool $ :solution? l
          :examples $ []
          :schema $ quote $ Fn Log (-> edn-diff/TwigVal)
        'encode-message-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-message-twig (m)
            edn-diff/TwigVal :map $ []
              edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |id) :val $ edn-diff/TwigVal :string $ :id m
              edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |text) :val $ edn-diff/TwigVal :string $ :text m
          :examples $ []
          :schema $ quote $ Fn Message (-> edn-diff/TwigVal)
        'encode-optional-store-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-optional-store-twig (maybe-store)
            match maybe-store
              (:none) (edn-diff/TwigVal :nil)
              (:some s)
                let
                    user-twig $ match (:user s)
                      (:none) (edn-diff/TwigVal :nil)
                      (:some u) (encode-user-view-twig u)
                  edn-diff/TwigVal :map $ []
                    edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |logged-in?) :val $ edn-diff/TwigVal :bool $ :logged-in? s
                    edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |session) :val $ encode-session-twig $ :session s
                    edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |user) :val user-twig
                    edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |router) :val $ encode-router-view-twig $ :router s
                    edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |count) :val $ edn-diff/TwigVal :number $ :count s
                    edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |color) :val $ edn-diff/TwigVal :string $ :color s
                    edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |reel-length) :val $ edn-diff/TwigVal :number $ :reel-length s
          :examples $ []
          :schema $ quote $ Fn (Option ClientStore) (-> edn-diff/TwigVal)
        'encode-page-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-page-twig (p)
            match p
              (:home issues)
                edn-diff/TwigVal :map $ []
                  edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |kind) :val $ edn-diff/TwigVal :tag |home
                  edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |data) :val $ encode-issues-map-twig issues
              (:archived issues)
                edn-diff/TwigVal :map $ []
                  edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |kind) :val $ edn-diff/TwigVal :tag |archived
                  edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |data) :val $ encode-issues-map-twig issues
              (:issue maybe-issue)
                edn-diff/TwigVal :map $ []
                  edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |kind) :val $ edn-diff/TwigVal :tag |issue
                  edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |data) :val $ match maybe-issue
                    (:none) (edn-diff/TwigVal :nil)
                    (:some it) (encode-issue-twig it)
              (:profile members)
                edn-diff/TwigVal :map $ []
                  edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |kind) :val $ edn-diff/TwigVal :tag |profile
                  edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |data) :val $ edn-diff/TwigVal :map $ map (&map:to-list members)
                    fn (pair)
                      edn-diff/TwigEntry :key
                        edn-diff/TwigKey :number $ &list:nth pair 0
                        , :val $ edn-diff/twig-opt-str $ &list:nth pair 1
              (:unknown)
                edn-diff/TwigVal :map $ [] $ edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |kind) :val (edn-diff/TwigVal :tag |unknown)
          :examples $ []
          :schema $ quote $ Fn Page (-> edn-diff/TwigVal)
        'encode-router-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-router-twig (r)
            let
                nested-twig $ match (:router r)
                  (:none) (edn-diff/TwigVal :nil)
                  (:some sub) (encode-router-twig sub)
              edn-diff/TwigVal :map $ []
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |name) :val $ edn-diff/TwigVal :tag $ .to-string (:name r)
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |title) :val $ edn-diff/twig-opt-str $ :title r
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |data) :val $ edn-diff/twig-opt-str $ :data r
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |router) :val nested-twig
          :examples $ []
          :schema $ quote $ Fn Router (-> edn-diff/TwigVal)
        'encode-router-view-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-router-view-twig (rv)
            let
                nested-twig $ match (:router rv)
                  (:none) (edn-diff/TwigVal :nil)
                  (:some sub) (encode-router-twig sub)
              edn-diff/TwigVal :map $ []
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |name) :val $ edn-diff/TwigVal :tag $ .to-string (:name rv)
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |title) :val $ edn-diff/twig-opt-str $ :title rv
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |data) :val $ encode-page-twig $ :data rv
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |router) :val nested-twig
          :examples $ []
          :schema $ quote $ Fn RouterView (-> edn-diff/TwigVal)
        'encode-session-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-session-twig (s)
            let
                id-twig $ match (:id s)
                  (:none) (edn-diff/TwigVal :nil)
                  (:some n) (edn-diff/TwigVal :number n)
                msgs-twig $ edn-diff/TwigVal :map $ map
                  &map:to-list $ :messages s
                  fn (pair)
                    edn-diff/TwigEntry :key
                      edn-diff/TwigKey :string $ &list:nth pair 0
                      , :val $ encode-message-twig $ &list:nth pair 1
              edn-diff/TwigVal :map $ []
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |id) :val id-twig
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |user-id) :val $ edn-diff/twig-opt-str $ :user-id s
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |nickname) :val $ edn-diff/twig-opt-str $ :nickname s
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |router) :val $ encode-router-twig $ :router s
                edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |messages) :val msgs-twig
          :examples $ []
          :schema $ quote $ Fn Session (-> edn-diff/TwigVal)
        'encode-user-view-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-user-view-twig (u)
            edn-diff/TwigVal :map $ []
              edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |id) :val $ edn-diff/TwigVal :string $ :id u
              edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |name) :val $ edn-diff/TwigVal :string $ :name u
              edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |nickname) :val $ edn-diff/twig-opt-str $ :nickname u
              edn-diff/TwigEntry :key (edn-diff/TwigKey :tag |avatar) :val $ edn-diff/twig-opt-str $ :avatar u
          :examples $ []
          :schema $ quote $ Fn UserView (-> edn-diff/TwigVal)
        'issue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def issue
            Issue :id | :content | :author-id None :created-time 0 :touched-time 0 :desc | :solved? false :logs $ {}
          :examples $ []
          :schema $ quote Issue
        'log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def log
            Log :id | :content | :user-id None :created-time 0 :solution? false
          :examples $ []
          :schema $ quote Log
        'parse-auth $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-auth (text)
            match (try-parse-cirru-edn-as text app.schema/Auth)
              (:ok a) (Result :ok a)
              (:err _)
                let
                    trimmed $ trim text
                    normalized $ if (starts-with? trimmed "|:: :auth ")
                      str "|%:: 'Auth :auth " $ slice trimmed 9
                      if (starts-with? trimmed "|:: 'auth ")
                        str "|%:: 'Auth :auth " $ slice trimmed 9
                        , text
                  match (try-parse-cirru-edn-as normalized app.schema/Auth)
                    (:ok a) (Result :ok a)
                    (:err _) (Result :err "|Invalid saved authentication data")
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result Auth String
          :tests $ [] $ %{} 'TestEntry (:name |saved-credentials-roundtrip)
            :code $ quote $ do
              assert=
                Result :ok $ Auth :auth |tester |password
                parse-auth $ format-cirru-edn $ Auth :auth |tester |password
              assert=
                Result :ok $ Auth :auth |tester |password
                parse-auth $ format-cirru-edn $ :: :auth |tester |password
        'parse-database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-database (text)
            match (try-parse-cirru-edn-as text app.schema/Db)
              (:ok db) (Result :ok db)
              (:err _)
                match (edn:parse text)
                  (:err e) (Result :err e)
                  (:ok v)
                    match v
                      (:map m)
                        let
                            sessions-res $ match
                              get m $ EdnValue :tag |sessions
                              (:none)
                                Result :ok $ {}
                              (:some sv)
                                match sv
                                  (:map sm)
                                    foldl (&map:to-list sm)
                                      Result :ok $ {}
                                      fn (acc-res pair)
                                        match acc-res
                                          (:err e) (Result :err e)
                                          (:ok acc)
                                            match (&list:nth pair 0)
                                              (:number sid)
                                                match
                                                  edn-diff/edn->twig-val $ &list:nth pair 1
                                                  (:err e) (Result :err e)
                                                  (:ok tv)
                                                    match (decode-twig-session tv)
                                                      (:err e) (Result :err e)
                                                      (:ok sess)
                                                        Result :ok $ assoc acc sid sess
                                              _ $ Result :err "|Expected numeric session id"
                                  _ $ Result :err "|Expected map for :sessions"
                            users-res $ match
                              get m $ EdnValue :tag |users
                              (:none)
                                Result :ok $ {}
                              (:some uv)
                                match uv
                                  (:map um)
                                    foldl (&map:to-list um)
                                      Result :ok $ {}
                                      fn (acc-res pair)
                                        match acc-res
                                          (:err e) (Result :err e)
                                          (:ok acc)
                                            match (&list:nth pair 0)
                                              (:string uid)
                                                match
                                                  decode-edn-user $ &list:nth pair 1
                                                  (:err e) (Result :err e)
                                                  (:ok u)
                                                    Result :ok $ assoc acc uid u
                                              _ $ Result :err "|Expected string user id"
                                  _ $ Result :err "|Expected map for :users"
                            issues-res $ match
                              get m $ EdnValue :tag |issues
                              (:none)
                                Result :ok $ {}
                              (:some iv)
                                match (edn-diff/edn->twig-val iv)
                                  (:err e) (Result :err e)
                                  (:ok tv) (decode-twig-issues tv)
                          match sessions-res
                            (:err e) (Result :err e)
                            (:ok sessions)
                              match users-res
                                (:err e) (Result :err e)
                                (:ok users)
                                  match issues-res
                                    (:err e) (Result :err e)
                                    (:ok issues)
                                      Result :ok $ Db :sessions sessions :users users :issues issues
                      _ $ Result :err "|Expected map for Db"
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result Db String
          :tests $ []
            %{} 'TestEntry (:name |reads-legacy-business-data)
              :code $ quote $ match
                parse-database "|{}\n  :users $ {}\n    |u1 $ {} (:id |u1) (:name |demo) (:password |hash) (:nickname |nick) (:avatar nil)\n  :sessions $ {}\n    1 $ {} (:id 1) (:user-id |u1) (:nickname nil)\n      :router $ {} (:name :issue) (:data |i1) (:router nil)\n      :messages $ {}\n        |m1 $ {} (:id |m1) (:text |hello)\n  :issues $ {}\n    |i1 $ {} (:id |i1) (:content |question) (:author-id |u1) (:created-time 10) (:touched-time 20) (:desc |details) (:solved? false)\n      :logs $ {}\n        |l1 $ {} (:id |l1) (:content |answer) (:user-id |u1) (:created-time 30) (:solution? true)"
                (:err detail) (raise detail)
                (:ok db)
                  let
                      found-user $ .unwrap $ get (:users db) |u1
                      found-session $ .unwrap $ get (:sessions db) 1
                      found-issue $ .unwrap $ get (:issues db) |i1
                      found-log $ .unwrap $ get (:logs found-issue) |l1
                    assert= |hash $ :password found-user
                    assert= (Some |nick) (:nickname found-user)
                    assert= None $ :avatar found-user
                    assert= (Some |u1) (:user-id found-session)
                    assert= (Some |i1)
                      :data $ :router found-session
                    assert= |hello $ :text $ .unwrap
                      get (:messages found-session) |m1
                    assert= |question $ :content found-issue
                    assert= 20 $ :touched-time found-issue
                    assert= |answer $ :content found-log
                    assert= true $ :solution? found-log
                    assert= (Some |u1) (:user-id found-log)
              :tags $ #{} :server
            %{} 'TestEntry (:name |roundtrips-typed-business-data)
              :code $ quote $ let
                  saved-user $ struct-with user (:id |u1) (:name |demo) (:password |hash)
                  saved-log $ struct-with log (:id |l1) (:content |answer)
                    :user-id $ Some |u1
                  saved-issue $ struct-with issue (:id |i1) (:content |question)
                    :logs $ {} $ |l1 saved-log
                  saved-session $ struct-with session
                    :id $ Some 1
                    :router $ struct-with router (:name :issue)
                      :data $ Some |i1
                      :router $ Some $ struct-with router (:name :profile)
                  db $ struct-with database
                    :users $ {} $ |u1 saved-user
                    :issues $ {} $ |i1 saved-issue
                    :sessions $ {} $ 1 saved-session
                assert= (Result :ok db)
                  parse-database $ format-cirru-edn db
              :tags $ #{} :server
            %{} 'TestEntry (:name |rejects-invalid-stored-password)
              :code $ quote $ match
                parse-database "|{} (:users ({} (|u1 $ {} (:id |u1) (:name |demo) (:password 42))))"
                (:ok _)
                  raise "|Invalid stored password must not be silently accepted"
                (:err detail)
                  assert= true $ .includes? detail |password
              :tags $ #{} :server
        'parse-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-op (text)
            match (try-parse-cirru-edn-as text app.schema/Op)
              (:ok op) (Result :ok op)
              (:err err-msg)
                let
                    trimmed $ trim text
                  if (starts-with? trimmed "|:: :issue/add nil")
                    Result :ok $ Op :issue/add "|default content"
                    if (starts-with? trimmed "|:: :user/log-out nil")
                      Result :ok $ Op :user/log-out
                      if (starts-with? trimmed "|:: :issue/update")
                        let
                            body $ trim $ slice trimmed 17
                            body-clean $ if (starts-with? body |$)
                              trim $ slice body 1
                              , body
                          match (edn:parse body-clean)
                            (:err e) (Result :err e)
                            (:ok v)
                              match (edn-diff/edn->twig-val v)
                                (:err e) (Result :err e)
                                (:ok tv)
                                  match tv
                                    (:map entries)
                                      let
                                          id-res $ match (twig-get-field entries |id)
                                            (:err e) (Result :err e)
                                            (:ok x) (twig-str x)
                                          content-res $ match
                                            edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |content
                                            (:none) (Result :ok None)
                                            (:some x) (twig-opt-str-decode x)
                                          desc-res $ match
                                            edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |desc
                                            (:none) (Result :ok None)
                                            (:some x) (twig-opt-str-decode x)
                                        match id-res
                                          (:err e) (Result :err e)
                                          (:ok id)
                                            match content-res
                                              (:err e) (Result :err e)
                                              (:ok content)
                                                match desc-res
                                                  (:err e) (Result :err e)
                                                  (:ok desc)
                                                    Result :ok $ Op :issue/update $ IssueEdit :id id :content content :desc desc
                                    _ $ Result :err "|Expected map for IssueEdit"
                        Result :err err-msg
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result Op String
          :tests $ [] $ %{} 'TestEntry (:name |legacy-and-owned-issue-operations)
            :code $ quote $ let
                edit $ IssueEdit :id |i1 :content (Some |changed) :desc None
                op $ Op :issue/update edit
              assert= (Result :ok op)
                parse-op "|:: :issue/update $ {} (:id |i1) (:content |changed)"
              assert= (Result :ok op)
                parse-op $ format-cirru-edn op
              assert=
                Result :ok $ Op :issue/add "|default content"
                parse-op "|:: :issue/add nil"
            :tags $ #{} :server
        'router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def router
            Router :name :home :title None :data None :router None
          :examples $ []
          :schema $ quote Router
        'session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def session
            Session :id None :user-id None :nickname None :router router :messages $ {}
          :examples $ []
          :schema $ quote Session
        'twig-bool $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-bool (v)
            match v
              (:bool b) (Result :ok b)
              _ $ Result :err "|Expected bool"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Bool String
        'twig-get-field $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-get-field (entries k)
            match
              edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag k
              (:some v) (Result :ok v)
              (:none)
                Result :err $ str "|Missing field :" k
          :examples $ []
          :schema $ quote $ Fn (List edn-diff/TwigEntry) String
            -> $ Result edn-diff/TwigVal String
        'twig-num $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-num (v)
            match v
              (:number n) (Result :ok n)
              _ $ Result :err "|Expected number"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Number String
        'twig-opt-str-decode $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-opt-str-decode (v)
            match v
              (:nil) (Result :ok None)
              (:string s)
                Result :ok $ Some s
              _ $ Result :err "|Expected string or nil"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result (Option String) String
        'twig-str $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-str (v)
            match v
              (:string s) (Result :ok s)
              _ $ Result :err "|Expected string"
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result String String
        'user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def user
            User :id | :name | :password | :nickname None :avatar None
          :examples $ []
          :schema $ quote User
        'wire-classes $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def wire-classes ({})
          :examples $ []
          :schema $ quote $ Map Tag Any
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
          :require $ recollect.edn-diff :as edn-diff
    'app.server $ %{} 'FileEntry
      :defs $ {}
        '*client-caches $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *client-caches ({})
          :examples $ []
          :schema $ quote $ Ref (Map Number schema/ClientStore)
        '*initial-db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *initial-db
            if (path-exists? storage-file)
              do (println "|Found local EDN data")
                match
                  schema/parse-database $ read-file storage-file
                  (:ok db) db
                  (:err detail)
                    raise $ str "|Invalid stored database: " detail
              do (println "|Found no data") schema/database
          :examples $ []
          :schema $ quote $ Ref schema/Db
        '*reader-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reader-reel @*reel
          :examples $ []
          :schema $ quote $ Ref (ReelState schema/Db)
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel
            ReelState :base @*initial-db :db @*initial-db :records ([]) :merged? false
          :examples $ []
          :schema $ quote $ Ref (ReelState schema/Db)
        '*tasks $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *tasks ([])
          :examples $ []
          :schema $ quote $ Ref (List FfiTask)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op sid)
            let
                op-id $ generate-id!
                op-time $ get-timestamp $ get-time!
              if config/dev? $ println |Dispatch! (&enum:nth op 0) sid
              match op
                (:effect/persist) (persist-db!)
                _ $ reset! *reel $ reel-reducer @*reel updater op sid op-id op-time config/dev?
              , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op Number (-> Unit) (:features :io :state)
        'get-backup-path! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-backup-path! ()
            let
                now $ extract-time $ get-time!
              join-path calcit-dirname |backups
                str $ .unwrap $ get now :month
                str
                  .unwrap $ get now :day
                  , |-snapshot.cirru
          :examples $ []
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-backup-path-layout)
            :code $ quote $ let
                path $ get-backup-path!
              assert= true $ .includes? path |backups/
              assert= true $ .ends-with? path |-snapshot.cirru
            :tags $ #{} :server
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            let
                port $ match (get-env |port)
                  (:none) (:port config/site)
                  (:some text)
                    match (parse-float text)
                      (:ok value) value
                      (:err _)
                        raise $ str "|Invalid port: " text
              identity @*reader-reel
              reset! *tasks $ [] (run-server! port) (set-interval! 200 render-loop!) (set-interval! 600000 persist-db!) (on-ctrl-c! on-exit!)
              println $ str "|Server started on port:" port
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'on-exit! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-exit! () (stop-tasks!) (persist-db!) (quit! 0)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'persist-db! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-db! ()
            let
                file-content $ format-cirru-edn $ struct-with (:db @*reel)
                  :sessions $ {}
                storage-path storage-file
                backup-path $ get-backup-path!
              check-write-file! storage-path file-content
              check-write-file! backup-path file-content
              , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (println "|Code updated..")
            if (not config/dev?) (raise "|reloading only happens in dev mode")
            reset! *reel $ refresh-reel @*reel @*initial-db replay-updater
            render-loop!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'render-loop! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-loop! ()
            let
                snapshot @*reel
              when
                not $ identical? @*reader-reel snapshot
                when (sync-clients! snapshot) (reset! *reader-reel snapshot)
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'replay-updater $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn replay-updater (db op-edn sid-edn op-id-edn op-time-edn)
            let
                op $ match op-edn
                  (:string s)
                    match (schema/parse-op s)
                      (:ok decoded) decoded
                      (:err detail)
                        raise $ str "|Invalid recorded operation: " detail
                  _ $ raise "|Expected string-encoded Op in reel record"
                sid $ match sid-edn
                  (:number n) n
                  _ $ raise "|Expected numeric sid in reel record"
                op-id $ match op-id-edn
                  (:string s) s
                  _ $ raise "|Expected string op-id in reel record"
                op-time $ match op-time-edn
                  (:number n) n
                  _ $ raise "|Expected numeric op-time in reel record"
              updater db op sid op-id op-time
          :examples $ []
          :schema $ quote $ Fn schema/Db EdnValue EdnValue EdnValue EdnValue (-> schema/Db) (:features :io)
          :tests $ [] $ %{} 'TestEntry (:name |replays-typed-business-records)
            :code $ quote $ let
                base schema/database
                initial $ ReelState :base base :db base :records ([]) :merged? false
                recorded $ reel-reducer initial updater (schema/Op :issue/add |question) 1 |i1 10 true
                replayed $ refresh-reel recorded base replay-updater
              assert= (:db recorded) (:db replayed)
              assert= |question $ :content $ .unwrap
                get
                  :issues $ :db replayed
                  , |i1
            :tags $ #{} :server
        'run-server! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn run-server! (port)
            wss-serve!
              {} $ :port port
              fn (event)
                hint-fn $ Fn wss.core/WssEvent $ -> Unit
                match event
                  (:connect sid)
                    do
                      dispatch! (schema/Op :session/connect) sid
                      println "|New client."
                  (:message sid text)
                    match (schema/parse-op text)
                      (:ok op) (dispatch! op sid)
                      (:err detail) (eprintln "|Rejected client operation:" detail)
                  (:disconnect sid)
                    do (println "|Client closed!")
                      dispatch! (schema/Op :session/disconnect) sid
                  (:blob sid _) (eprintln "|Ignoring binary client packet:" sid)
                , &unit
          :examples $ []
          :schema $ quote $ Fn Number (-> FfiTask) (:features :io :state)
        'stop-tasks! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn stop-tasks! ()
            .each @*tasks $ fn (task)
              hint-fn $ Fn FfiTask $ -> Unit
              .cancel! task
            reset! *tasks $ []
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'storage-file $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def storage-file
            if (empty? calcit-dirname)
              str calcit-dirname $ :storage-file config/site
              str calcit-dirname |/ $ :storage-file config/site
          :examples $ []
          :schema $ quote String
        'sync-clients! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sync-clients! (reel)
            let
                db $ :db reel
                complete? $ ref true
                reel-length $ .len $ :records reel
              .each
                .to-list $ .keys $ :sessions db
                fn (sid)
                  hint-fn $ Fn Number $ -> Unit
                  let
                      session $ .unwrap $ get (:sessions db) sid
                      old-twig $ schema/encode-optional-store-twig $ get @*client-caches sid
                      new-store $ twig-container db session reel-length
                      new-twig $ schema/encode-optional-store-twig $ Some new-store
                      changes $ edn-diff/diff-twig-val old-twig new-twig
                    when
                      not $ empty? changes
                      match
                        wss-send! sid $ edn-diff/format-patch-frame changes
                        (:accepted) (swap! *client-caches assoc sid new-store)
                        _ $ do (reset! complete? false) (eprintln "|Client patch was not accepted:" sid)
                    , &unit
              , @complete?
          :examples $ []
          :schema $ quote $ Fn (ReelState schema/Db) (-> Bool) (:features :io :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.server
          :require (app.schema :as schema)
            app.updater :refer $ updater
            cumulo-reel.core :refer $ ReelState reel-reducer refresh-reel
            app.config :as config
            app.twig.container :refer $ twig-container
            recollect.edn-diff :as edn-diff
            wss.core :refer $ wss-serve! wss-send!
            app.$meta :refer $ calcit-dirname
            calcit.std.fs :refer $ path-exists? check-write-file!
            calcit.std.time :refer $ set-interval!
            calcit.std.date :refer $ get-time! extract-time get-timestamp
            calcit.std.process :refer $ on-ctrl-c!
            calcit.std.path :refer $ join-path
    'app.twig.container $ %{} 'FileEntry
      :defs $ {}
        'twig-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-container (db session reel-length)
            let
                user $ match (:user-id session)
                  (:none) None
                  (:some id)
                    .map
                      get (:users db) id
                      , twig-user
                logged-in? $ .some? user
                router $ :router session
                page $ if logged-in?
                  match (:name router)
                    :home $ schema/Page :home $ .filter-kv (:issues db)
                      fn (id issue)
                        not $ :solved? issue
                    :archived $ schema/Page :archived $ .filter-kv (:issues db)
                      fn (id issue) (:solved? issue)
                    :issue $ schema/Page :issue $ match (:data router)
                      (:none) None
                      (:some id)
                        get (:issues db) id
                    :profile $ schema/Page :profile $ twig-members (:sessions db) (:users db)
                    _ $ schema/Page :unknown
                  schema/Page :home $ {}
              schema/ClientStore :logged-in? logged-in? :session session :user user :router
                schema/RouterView :name (:name router) :title (:title router) :data page :router $ :router router
                , :count
                  count $ :sessions db
                  , :color
                    if logged-in? (rand-hex-color!) |
                    , :reel-length reel-length
          :examples $ []
          :schema $ quote $ Fn schema/Db schema/Session Number (-> schema/ClientStore)
          :tests $ [] $ %{} 'TestEntry (:name |projects-private-user-and-route-data)
            :code $ quote $ let
                connected $ app.updater/updater schema/database (schema/Op :session/connect) 1 |c1 0
                registered $ app.updater/updater connected (schema/Op :user/sign-up |demo |pw) 1 |u1 1
                added $ app.updater/updater registered (schema/Op :issue/add |question) 1 |i1 2
                session $ .unwrap $ get (:sessions added) 1
                view $ twig-container added session 3
                projected-user $ .unwrap $ :user view
                solved $ app.updater/updater added (schema/Op :issue/toggle-solved |i1) 1 |solve 3
                archived-route $ struct-with schema/router $ :name :archived
                archived-db $ app.updater/updater solved (schema/Op :router/change archived-route) 1 |route 4
                archived-view $ twig-container archived-db
                  .unwrap $ get (:sessions archived-db) 1
                  , 0
                guest-view $ twig-container added schema/session 0
              assert= true $ :logged-in? view
              assert= 3 $ :reel-length view
              assert= |demo $ :name projected-user
              assert= false $ contains-field? projected-user :password
              match
                :data $ :router view
                (:home issues)
                  assert= true $ contains? issues |i1
                _ $ raise "|Expected home issue projection"
              match
                :data $ :router archived-view
                (:archived issues)
                  assert= true $ :solved? $ .unwrap (get issues |i1)
                _ $ raise "|Expected archived issue projection"
              assert= false $ :logged-in? guest-view
              assert= None $ :user guest-view
              match
                :data $ :router guest-view
                (:home issues)
                  assert= ({}) issues
                _ $ raise "|Guest must not receive business issue data"
              assert= (Some |demo)
                .unwrap $ get
                  twig-members (:sessions added) (:users added)
                  , 1
            :tags $ #{} :server
        'twig-members $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-members (sessions users)
            filter-map-kv sessions $ fn (sid session)
              hint-fn $ Fn Number schema/Session $ ->
                MapEntryDecision Number $ Option String
              MapEntryDecision :keep sid $ match (:user-id session)
                (:none) None
                (:some id)
                  .map (get users id)
                    fn (user) (:name user)
          :examples $ []
          :schema $ quote $ Fn (Map Number schema/Session) (Map String schema/User)
            -> $ Map Number $ Option String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.twig.container
          :require
            app.twig.user :refer $ twig-user
            calcit.std.rand :refer $ rand-hex-color!
            app.schema :as schema
    'app.twig.user $ %{} 'FileEntry
      :defs $ {} $ 'twig-user
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-user (user)
            schema/UserView :id (:id user) :name (:name user) :nickname (:nickname user) :avatar $ :avatar user
          :examples $ []
          :schema $ quote $ Fn schema/User (-> schema/UserView)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.twig.user
          :require $ app.schema :as schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (db op sid op-id op-time)
            match op
              (:session/connect) (session/connect db sid op-id op-time)
              (:session/disconnect) (session/disconnect db sid op-id op-time)
              (:session/remove-message id) (session/remove-message db id sid op-id op-time)
              (:user/log-in username password) (user/log-in db username password sid op-id op-time)
              (:user/sign-up username password) (user/sign-up db username password sid op-id op-time)
              (:user/log-out) (user/log-out db nil sid op-id op-time)
              (:router/change data) (router/change db data sid op-id op-time)
              (:issue/add content) (issue/add-issue db content sid op-id op-time)
              (:issue/del id) (issue/del-issue db id sid op-id op-time)
              (:issue/update data) (issue/update-issue db data sid op-id op-time)
              (:issue/toggle-solved id) (issue/toggle-solved db id sid op-id op-time)
              (:issue/touch id) (issue/touch-issue db id sid op-id op-time)
              (:issue/add-log data) (issue/add-issue-log db data sid op-id op-time)
              (:issue/update-log data) (issue/update-issue-log db data sid op-id op-time)
              (:issue/del-log data) (issue/del-issue-log db data sid op-id op-time)
              (:effect/persist) db
              (:reel/reset) db
              (:reel/merge) db
              (:states cursor state) db
              (:effect/connect) db
          :examples $ []
          :schema $ quote $ Fn schema/Db schema/Op Number String Number (-> schema/Db) (:features :io)
          :tests $ []
            %{} 'TestEntry (:name |issue-and-log-editing)
              :code $ quote $ let
                  connected $ updater app.schema/database (app.schema/Op :session/connect) 1 |connect 0
                  registered $ updater connected (app.schema/Op :user/sign-up |demo |pw) 1 |u1 1
                  added $ updater registered (app.schema/Op :issue/add |question) 1 |i1 10
                  content-edit $ app.schema/IssueEdit :id |i1 :content (Some |changed) :desc None
                  changed $ updater added (app.schema/Op :issue/update content-edit) 1 |change 11
                  desc-edit $ app.schema/IssueEdit :id |i1 :content None :desc $ Some |details
                  described $ updater changed (app.schema/Op :issue/update desc-edit) 1 |desc 12
                  logged $ updater described
                    app.schema/Op :issue/add-log $ app.schema/AddLog :issue-id |i1 :content |answer
                    , 1 |l1 20
                  updated-log $ updater logged
                    app.schema/Op :issue/update-log $ app.schema/LogEdit :issue-id |i1 :id |l1 :content |corrected
                    , 1 |edit 30
                  solved $ updater updated-log (app.schema/Op :issue/toggle-solved |i1) 1 |solve 40
                  found $ .unwrap $ get (:issues solved) |i1
                  log $ .unwrap $ get (:logs found) |l1
                assert= |changed $ :content found
                assert= |details $ :desc found
                assert= (Some |u1) (:author-id found)
                assert= 10 $ :created-time found
                assert= 10 $ :touched-time found
                assert= true $ :solved? found
                assert= |corrected $ :content log
                assert= 20 $ :created-time log
                assert= (Some |u1) (:user-id log)
                assert= false $ :solution? log
                assert= (Result :ok solved)
                  app.schema/parse-database $ format-cirru-edn solved
              :tags $ #{} :server
            %{} 'TestEntry (:name |preserves-unimplemented-delete-operations)
              :code $ quote $ let
                  db $ updater app.schema/database (app.schema/Op :issue/add |question) 1 |i1 0
                  log-ref $ app.schema/LogRef :issue-id |i1 :id |l1
                assert= db $ updater db (app.schema/Op :issue/del-log log-ref) 1 |d1 1
                assert= db $ updater db (app.schema/Op :issue/del |i1) 1 |d2 2
                assert= db $ updater db (app.schema/Op :issue/touch |i1) 1 |t1 3
              :tags $ #{} :server
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require (app.updater.session :as session) (app.updater.user :as user) (app.updater.router :as router) (app.updater.issue :as issue) (app.schema :as schema)
            respo-message.updater :refer $ update-messages
    'app.updater.issue $ %{} 'FileEntry
      :defs $ {}
        'add-issue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn add-issue (db content sid op-id op-time)
            struct-with db $ :issues $ assoc (:issues db) op-id
              struct-with schema/issue (:id op-id) (:content content)
                :author-id $ session/user-id db sid
                :created-time op-time
                :touched-time op-time
                :desc |...
          :examples $ []
          :schema $ quote $ Fn schema/Db String Number String Number (-> schema/Db)
        'add-issue-log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn add-issue-log (db data sid op-id op-time)
            match
              get (:issues db) (:issue-id data)
              (:none) db
              (:some current)
                struct-with db $ :issues $ assoc (:issues db) (:issue-id data)
                  struct-with current $ :logs $ assoc (:logs current) op-id
                    struct-with schema/log (:id op-id)
                      :content $ :content data
                      :user-id $ session/user-id db sid
                      :created-time op-time
          :examples $ []
          :schema $ quote $ Fn schema/Db schema/AddLog Number String Number (-> schema/Db)
        'del-issue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn del-issue (db op-data sid op-id op-time) (println |todo) db
          :examples $ []
          :schema $ quote $ Fn schema/Db String Number String Number (-> schema/Db) (:features :io)
        'del-issue-log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn del-issue-log (db op-data sid op-id op-time) (println |TODO) db
          :examples $ []
          :schema $ quote $ Fn schema/Db schema/LogRef Number String Number (-> schema/Db) (:features :io)
        'toggle-solved $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn toggle-solved (db issue-id sid op-id op-time)
            match
              get (:issues db) issue-id
              (:none) db
              (:some current)
                struct-with db $ :issues $ assoc (:issues db) issue-id
                  struct-with current $ :solved? $ not (:solved? current)
          :examples $ []
          :schema $ quote $ Fn schema/Db String Number String Number (-> schema/Db)
        'touch-issue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn touch-issue (db op-data sid op-id op-time) (println |TODO) db
          :examples $ []
          :schema $ quote $ Fn schema/Db String Number String Number (-> schema/Db) (:features :io)
        'update-issue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn update-issue (db data sid op-id op-time)
            match
              get (:issues db) (:id data)
              (:none) db
              (:some current)
                struct-with db $ :issues $ assoc (:issues db) (:id data)
                  struct-with current
                    :content $ .unwrap-or (:content data) (:content current)
                    :desc $ .unwrap-or (:desc data) (:desc current)
          :examples $ []
          :schema $ quote $ Fn schema/Db schema/IssueEdit Number String Number (-> schema/Db)
        'update-issue-log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn update-issue-log (db data sid op-id op-time)
            match
              get (:issues db) (:issue-id data)
              (:none) db
              (:some current)
                match
                  get (:logs current) (:id data)
                  (:none) db
                  (:some found)
                    struct-with db $ :issues $ assoc (:issues db) (:issue-id data)
                      struct-with current $ :logs $ assoc (:logs current) (:id data)
                        struct-with found $ :content $ :content data
          :examples $ []
          :schema $ quote $ Fn schema/Db schema/LogEdit Number String Number (-> schema/Db)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.issue
          :require (app.schema :as schema) (app.updater.session :as session)
    'app.updater.router $ %{} 'FileEntry
      :defs $ {} $ 'change
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn change (db router sid op-id op-time)
            match
              get (:sessions db) sid
              (:none) db
              (:some current)
                struct-with db $ :sessions $ assoc (:sessions db) sid
                  struct-with current $ :router router
          :examples $ []
          :schema $ quote $ Fn app.schema/Db app.schema/Router Number String Number (-> app.schema/Db)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.router
    'app.updater.session $ %{} 'FileEntry
      :defs $ {}
        'add-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn add-message (db sid op-id text)
            match
              get (:sessions db) sid
              (:none) db
              (:some current)
                struct-with db $ :sessions $ assoc (:sessions db) sid
                  struct-with current $ :messages $ assoc (:messages current) op-id (schema/Message :id op-id :text text)
          :examples $ []
          :schema $ quote $ Fn schema/Db Number String String (-> schema/Db)
        'connect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect (db sid op-id op-time)
            struct-with db $ :sessions $ assoc (:sessions db) sid
              struct-with schema/session $ :id $ Some sid
          :examples $ []
          :schema $ quote $ Fn schema/Db Number String Number (-> schema/Db)
          :tests $ [] $ %{} 'TestEntry (:name |session-lifecycle)
            :code $ quote $ let
                connected $ connect schema/database 1 |connect 0
                current $ .unwrap $ get (:sessions connected) 1
                messages $ {} $ |m1 (schema/Message :id |m1 :text |hello)
                with-message $ struct-with connected $ :sessions
                  assoc (:sessions connected) 1 $ struct-with current $ :messages messages
                removed $ remove-message with-message |m1 1 |remove 1
              assert= (Some 1) (:id current)
              assert= None $ :user-id current
              assert= :home $ :name $ :router current
              assert= ({})
                :messages $ .unwrap $ get (:sessions removed) 1
              assert= schema/database $ disconnect removed 1 |disconnect 2
            :tags $ #{} :server
        'disconnect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn disconnect (db sid op-id op-time)
            struct-with db $ :sessions $ dissoc (:sessions db) sid
          :examples $ []
          :schema $ quote $ Fn schema/Db Number String Number (-> schema/Db)
        'remove-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-message (db message-id sid op-id op-time)
            match
              get (:sessions db) sid
              (:none) db
              (:some session)
                struct-with db $ :sessions $ assoc (:sessions db) sid
                  struct-with session $ :messages $ dissoc (:messages session) message-id
          :examples $ []
          :schema $ quote $ Fn schema/Db String Number String Number (-> schema/Db)
        'user-id $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn user-id (db sid)
            match
              get (:sessions db) sid
              (:none) None
              (:some current) (:user-id current)
          :examples $ []
          :schema $ quote $ Fn schema/Db Number
            -> $ Option String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.session
          :require $ app.schema :as schema
    'app.updater.user $ %{} 'FileEntry
      :defs $ {}
        'log-in $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-in (db username password sid op-id op-time)
            match
              get (:sessions db) sid
              (:none) db
              (:some current)
                match
                  find
                    .to-list $ distinct-values $ :users db
                    fn (user)
                      = username $ :name user
                  (:none)
                    session/add-message db sid op-id $ str "|No user named: " username
                  (:some found)
                    if
                      = (md5 password) (:password found)
                      struct-with db $ :sessions $ assoc (:sessions db) sid
                        struct-with current $ :user-id $ Some (:id found)
                      session/add-message db sid op-id $ str "|Wrong password for " username
          :examples $ []
          :schema $ quote $ Fn schema/Db String String Number String Number (-> schema/Db)
        'log-out $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-out (db op-data sid op-id op-time)
            match
              get (:sessions db) sid
              (:none) db
              (:some current)
                struct-with db $ :sessions $ assoc (:sessions db) sid
                  struct-with current $ :user-id None
          :examples $ []
          :schema $ quote $ Fn schema/Db Nil Number String Number (-> schema/Db)
        'sign-up $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sign-up (db username password sid op-id op-time)
            match
              get (:sessions db) sid
              (:none) db
              (:some current)
                match
                  find
                    .to-list $ distinct-values $ :users db
                    fn (user)
                      = username $ :name user
                  (:some _)
                    session/add-message db sid op-id $ str "|Name is taken: " username
                  (:none)
                    struct-with db
                      :sessions $ assoc (:sessions db) sid $ struct-with current
                        :user-id $ Some op-id
                      :users $ assoc (:users db) op-id $ struct-with schema/user (:id op-id) (:name username)
                        :nickname $ Some username
                        :password $ md5 password
          :examples $ []
          :schema $ quote $ Fn schema/Db String String Number String Number (-> schema/Db)
          :tests $ [] $ %{} 'TestEntry (:name |authentication-flow)
            :code $ quote $ let
                connected $ session/connect schema/database 1 |c1 0
                registered $ sign-up connected |demo |secret 1 |u1 1
                logged-out $ log-out registered nil 1 |out 2
                wrong $ log-in logged-out |demo |wrong 1 |bad 3
                logged-in $ log-in wrong |demo |secret 1 |login 4
                duplicate $ sign-up logged-in |demo |another 1 |duplicate 5
                current $ .unwrap $ get (:sessions duplicate) 1
                saved-user $ .unwrap $ get (:users duplicate) |u1
              assert= (md5 |secret) (:password saved-user)
              assert= (Some |demo) (:nickname saved-user)
              assert= None $ :user-id $ .unwrap
                get (:sessions wrong) 1
              assert= (Some |u1) (:user-id current)
              assert= "|Wrong password for demo" $ :text $ .unwrap
                get (:messages current) |bad
              assert= "|Name is taken: demo" $ :text $ .unwrap
                get (:messages current) |duplicate
              assert= 1 $ count $ :users duplicate
            :tags $ #{} :server
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.user
          :require
            calcit.std.hash :refer $ md5
            app.schema :as schema
            app.updater.session :as session
