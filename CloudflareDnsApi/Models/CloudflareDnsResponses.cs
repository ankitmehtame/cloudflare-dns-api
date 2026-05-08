namespace CloudflareDnsApi.Models;

using System.Text.Json.Serialization;

public record CloudflareListDnsRecordsResponse(
    [property: JsonPropertyName("result")]
    DnsRecord[]? Result,
    [property: JsonPropertyName("success")]
    bool Success,
    [property: JsonPropertyName("errors")]
    object[] Errors,
    [property: JsonPropertyName("messages")]
    object[] Messages
);

public record CloudflareGetDnsRecordResponse(
    [property: JsonPropertyName("result")]
    DnsRecord? Result,
    [property: JsonPropertyName("success")]
    bool Success,
    [property: JsonPropertyName("errors")]
    object[] Errors,
    [property: JsonPropertyName("messages")]
    object[] Messages
);

public record DnsRecord(
    [property: JsonPropertyName("id")]
    string Id,
    [property: JsonPropertyName("type")]
    DnsRecordType Type,
    [property: JsonPropertyName("name")]
    string Name,
    [property: JsonPropertyName("content")]
    string Content,
    [property: JsonPropertyName("ttl")]
    int Ttl,
    [property: JsonPropertyName("proxied")]
    bool Proxied
);

public record CloudflareUpdateDnsRecordResponse(bool Success);

public record CloudflareDnsRecordResult(string Id, DnsRecordType Type, string Name, string Content, int Ttl, bool Proxied);

public enum CloudflareDnsUpdate { Updated, UpToDate, Unsuccessful };
