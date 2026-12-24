-- return {
--     --     on_attach = function(client, bufnr)
--     --         client.server_capabilities.semanticTokensProvider = nil
--     --     end,
-- }
return {
    root_markers = {
        ".project",
        ".classpath",
        "mvnw",
        "gradlew",
        "pom.xml",
        "build.gradle",
        ".git",
    },
}
