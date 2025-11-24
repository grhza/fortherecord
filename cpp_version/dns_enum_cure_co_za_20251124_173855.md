# 🔍 DNS Security Analysis Report

## 📋 Executive Summary

| Field | Value |
|-------|-------|
| **Target Domain** | `cure.co.za` |
| **Analysis Date** | Mon Nov 24 17:38:55 2025 |
| **Analyst** | ForTheRecord DNS Analyzer |
| **Scope** | DNS Records & Security Configuration |

---

## 📊 A Records

**Description:** IPv4 Address

### ✅ Records Found

```dns
156.38.154.7
```

---

## 📊 AAAA Records

**Description:** IPv6 Address

### ❌ No Records Found

> **Status:** No AAAA records discovered

---

## 📊 MX Records

**Description:** Mail Exchange Records

### ✅ Records Found

```dns
8 cure-co-za.mail.protection.outlook.com.
```

---

## 📊 TXT Records

**Description:** Text Records (SPF, Verification)

### ✅ Records Found

```dns
"v=spf1 include:spf.protection.outlook.com mx a include:spf.mbsrvs.com ~all"
"MS=BEA1FED9D7E7E3DA06563B6C21BFD174DE5E59B4"
```

---

## 📊 NS Records

**Description:** Name Servers

### ✅ Records Found

```dns
ns2.host-h.net.
ns2.dns-h.com.
ns1.host-h.net.
ns1.dns-h.com.
```

---

## 📊 SOA Records

**Description:** Start of Authority

### ✅ Records Found

```dns
ns1.host-h.net. postmaster.cure.co.za. 20251121 86400 1800 3600000 86400
```

---

## 📊 CAA Records

**Description:** Certificate Authority Authorization

### ❌ No Records Found

> **Status:** No CAA records discovered

**🚨 Security Impact:** Without CAA records, any Certificate Authority can issue certificates for this domain!

---

## 🛡️ Email Security Configuration

### 📧 SPF Records
```dns
"v=spf1 include:spf.protection.outlook.com mx a include:spf.mbsrvs.com ~all"
```
**⚠️ Security Status:** MODERATE - Soft fail policy

### 🔒 DMARC Records
```dns
"v=DMARC1;p=quarantine;sp=quarantine;adkim=s;aspf=s;rua=mailto:28d2fd52@mxtoolbox.dmarc-report.com;ruf=mailto:28d2fd52@forensics.dmarc-report.com;fo=1"
```
**✅ Security Status:** GOOD - Quarantine policy

### 🔑 DKIM Records
Checking common DKIM selectors...
```dns
selector1._domainkey.cure.co.za: selector1-cure-co-za._domainkey.curecoza.onmicrosoft.com.
"v=DKIM1; k=rsa; p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQDV3S7ghrw2gVbIVbRRjKCJkC5jVBM9iTWgCKjJWfFeNzmx6xEgFRCEG9159gyyYhPWzfkagu+jwFUbWl7/QRj2aVcf4dC5unE2NbR+Mog3zs5HWCJ/+w+FU+RhigKqePgkQ4L5fs2NXzpueAH1d7Tg4r5GlfyimgwBQSS1WXlvfQIDAQAB;"
selector2._domainkey.cure.co.za: selector2-cure-co-za._domainkey.curecoza.onmicrosoft.com.
"v=DKIM1; k=rsa; p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQCoUd4ni40zJnJ6r3OXsnbwcoIVBIfk33dVrKHg4ACL1NSxfFrem+FQfr3cZApzJ4S3ntG6imF/dUD+bDJsWGlzUYQVcbeccVJOssgrow6x2BcleC9BdFWiW0iNT78E9U+qBayT+jWWg2j9yl4rRNBBk8XO/bmSIgnShgA7Rh+GewIDAQAB;"

```
**✅ Security Status:** GOOD - DKIM records found
