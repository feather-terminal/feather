import Testing

@main
struct FeatherCoreTestRunner {
    static func main() async {
        await Testing.__swiftPMEntryPoint() as Never
    }
}
