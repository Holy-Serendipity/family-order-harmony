// Script for configuring the hvigor build system.
// For details about the plugin management mechanism, see the official documentation:
// https://developer.harmonyos.com/cn/docs/documentation/doc-guides/build_hvigor_0000001333241553

const { appConfig } = require('@ohos/hvigor-ohos-plugin');

module.exports = {
    system: appConfig({
        app: {
            // If there are multiple modules in the project, add the modules in the format of {"name":"module1", "srcPath":"./module1"}.
            modules: [
                {
                    "name": "entry",
                    "srcPath": "./entry"
                }
            ]
        }
    })
};