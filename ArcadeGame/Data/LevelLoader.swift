import Foundation

enum LevelLoaderError: Error {
    case fileNotFound(String)
    case decodingFailed(Error)
}

enum LevelLoader {
    static func load(levelId: String, in bundle: Bundle = .main) throws -> LevelData {
        guard let url = bundle.url(forResource: levelId, withExtension: "json") else {
            throw LevelLoaderError.fileNotFound(levelId)
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(LevelData.self, from: data)
        } catch {
            throw LevelLoaderError.decodingFailed(error)
        }
    }
}
