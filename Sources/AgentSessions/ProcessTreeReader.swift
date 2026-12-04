import Darwin
import Foundation

public protocol ProcessTreeReading {
    func descendantProcessIdentifiers(of processIdentifier: Int32) -> [Int32]
    func startDate(ofProcessIdentifier processIdentifier: Int32) -> Date?
    func arguments(ofProcessIdentifier processIdentifier: Int32) -> [String]
    func openFilePaths(ofProcessIdentifier processIdentifier: Int32) -> [String]
}

public final class LiveProcessTreeReader: ProcessTreeReading {
    public init() {}

    public func descendantProcessIdentifiers(of processIdentifier: Int32) -> [Int32] {
        let parentByChild = readParentByChild()
        var descendants: [Int32] = []
        for child in parentByChild.keys.sorted() {
            var walker = parentByChild[child]
            while let parent = walker, parent != 0 {
                if parent == processIdentifier {
                    descendants.append(child)
                    break
                }
                walker = parentByChild[parent]
            }
        }
        return descendants
    }

    public func startDate(ofProcessIdentifier processIdentifier: Int32) -> Date? {
        guard let info = readProcessInformation(of: processIdentifier) else { return nil }
        return Date(timeIntervalSince1970: TimeInterval(info.pbi_start_tvsec))
    }

    public func arguments(ofProcessIdentifier processIdentifier: Int32) -> [String] {
        var query = [CTL_KERN, KERN_PROCARGS2, processIdentifier]
        var size = 0
        guard sysctl(&query, UInt32(query.count), nil, &size, nil, 0) == 0, size > MemoryLayout<Int32>.size else {
            return []
        }
        var buffer = [UInt8](repeating: 0, count: size)
        guard sysctl(&query, UInt32(query.count), &buffer, &size, nil, 0) == 0 else { return [] }
        let argumentCount = buffer.withUnsafeBytes { $0.loadUnaligned(as: Int32.self) }
        guard argumentCount > 0 else { return [] }
        var offset = MemoryLayout<Int32>.size
        while offset < size, buffer[offset] != 0 { offset += 1 }
        while offset < size, buffer[offset] == 0 { offset += 1 }
        var arguments: [String] = []
        for _ in 0..<argumentCount {
            let start = offset
            while offset < size, buffer[offset] != 0 { offset += 1 }
            guard offset < size else { return [] }
            arguments.append(String(decoding: buffer[start..<offset], as: UTF8.self))
            offset += 1
        }
        return arguments
    }

    public func openFilePaths(ofProcessIdentifier processIdentifier: Int32) -> [String] {
        let bufferSize = proc_pidinfo(processIdentifier, PROC_PIDLISTFDS, 0, nil, 0)
        let entrySize = MemoryLayout<proc_fdinfo>.stride
        guard bufferSize > 0 else { return [] }
        var descriptors = [proc_fdinfo](repeating: proc_fdinfo(), count: Int(bufferSize) / entrySize)
        let bytesRead = descriptors.withUnsafeMutableBytes {
            proc_pidinfo(processIdentifier, PROC_PIDLISTFDS, 0, $0.baseAddress, bufferSize)
        }
        guard bytesRead > 0 else { return [] }
        return descriptors.prefix(Int(bytesRead) / entrySize).compactMap { descriptor in
            guard descriptor.proc_fdtype == PROX_FDTYPE_VNODE else { return nil }
            var info = vnode_fdinfowithpath()
            let size = Int32(MemoryLayout<vnode_fdinfowithpath>.size)
            let bytesRead = proc_pidfdinfo(processIdentifier, descriptor.proc_fd, PROC_PIDFDVNODEPATHINFO, &info, size)
            guard bytesRead == size else { return nil }
            return withUnsafeBytes(of: &info.pvip.vip_path) { bytes in
                guard let baseAddress = bytes.baseAddress else { return nil }
                return String(cString: baseAddress.assumingMemoryBound(to: CChar.self))
            }
        }
    }

    private func readParentByChild() -> [Int32: Int32] {
        let bufferSize = proc_listallpids(nil, 0)
        guard bufferSize > 0 else { return [:] }
        var identifiers = [Int32](repeating: 0, count: Int(bufferSize))
        let written = proc_listallpids(&identifiers, bufferSize * Int32(MemoryLayout<Int32>.size))
        guard written > 0 else { return [:] }

        var parentByChild: [Int32: Int32] = [:]
        for identifier in identifiers.prefix(Int(written)) where identifier > 0 {
            guard let info = readProcessInformation(of: identifier) else { continue }
            parentByChild[identifier] = Int32(info.pbi_ppid)
        }
        return parentByChild
    }

    private func readProcessInformation(of processIdentifier: Int32) -> proc_bsdinfo? {
        var info = proc_bsdinfo()
        let size = Int32(MemoryLayout<proc_bsdinfo>.size)
        let read = proc_pidinfo(processIdentifier, PROC_PIDTBSDINFO, 0, &info, size)
        guard read == size else { return nil }
        return info
    }
}
