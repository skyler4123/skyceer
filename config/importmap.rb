# Pin npm packages by running ./bin/importmap
#
# Lazy loading: only the entrypoint core (application, Turbo, Stimulus,
# stimulus-loading) is preloaded. Everything under controllers/ loads on
# demand via lazyLoadControllersFrom (see controllers/index.js), and the
# vendor pins below load only when a controller/helper actually imports
# them — `preload: false` keeps them out of every page's <head>.

pin "application"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "@hotwired--stimulus.js" # @3.2.2
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers", preload: false
pin "sweetalert2", preload: false # @11.26.3
pin "dayjs", preload: false # @1.11.19
pin "stimulus-use", preload: false # @0.52.3
pin "apexcharts", preload: false # @5.3.6
pin "swiper", preload: false # @12.1.3
pin "toastify-js", preload: false # @1.12.0
pin "centrifuge", preload: false # @5.7.0
pin "qrcode", preload: false # @5.39.0
pin "marked", preload: false # @18.1.0
pin "dompurify", preload: false # @3.5.1
pin "dayjs/plugin/timezone", to: "dayjs--plugin--timezone.js", preload: false # @1.11.19
pin "dayjs/plugin/utc", to: "dayjs--plugin--utc.js", preload: false # @1.11.19
pin "deep-chat", preload: false # @2.5.1
