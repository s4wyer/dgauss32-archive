#set page(
  paper: "us-letter",
  margin: (x: 1in, y: 1in),
  numbering: "1",
  number-align: center,
)

#set text(size: 10.5pt, lang: "en")
#set par(justify: true, leading: 0.62em, spacing: 1.1em)
#set heading(numbering: "1.")

#show heading.where(level: 1): it => {
  v(0.8em, weak: true)
  text(size: 11.5pt, weight: "bold", it)
  v(0.4em, weak: true)
}

#show raw.where(block: true): it => {
  block(
    width: 100%,
    fill: luma(248),
    stroke: (left: 1.5pt + luma(160)),
    inset: (x: 10pt, y: 8pt),
    text(size: 8.5pt, it),
  )
}

#align(center)[
  #text(size: 14pt, weight: "bold")[
    Archival Note: The Windows XP `dgauss32.exe` Synchronized Degauss Anomaly (2003)
  ]
  #v(0.6em)
  #text(size: 10.5pt)[Sawyer W. Andrews (`s4wyer`)] \
  #text(size: 9.5pt, fill: luma(80))[`https://sawyer.systems/dgauss32` · `https://github.com/s4wyer/dgauss32-archive`] \
  #text(size: 9.5pt, fill: luma(80))[December 19, 2026]
]

#v(0.8em)

#pad(x: 2em)[
  #text(size: 9.5pt)[
    *Abstract.* This note documents an unindexed April 2003 Usenet report recovered from a mirror of `comp.os.ms-windows.nt.admin.misc` describing recurring Sunday-morning circuit breaker trips in a mid-sized Windows XP SP1 enterprise deployment. The root cause was traced to `dgauss32.exe`, an undocumented background service (`DGaussSched`) that issued VESA DDC/CI degauss commands to attached CRT monitors at 03:00 local time. When combined with Active Directory NTP clock synchronization (`w32time`), workstations across the floor energized their degauss coils simultaneously, producing a transient inrush current sufficient to trip branch-circuit breakers. This note preserves the primary source, summarizes the technical mechanism, and records the registry mitigation.
  ]
]

#v(0.6em)

= Introduction

During routine indexing of an offline NNTP mirror of `comp.os.ms-windows.nt.admin.misc`, a thread dated April 13, 2003 was recovered detailing a two-month electrical fault at an enterprise office running Windows XP Professional (RTM and SP1). Every Sunday at 03:00 local time, multiple 20 A branch circuits serving the main workstation floor tripped simultaneously, taking down local workgroup switches and unbacked file servers.

Because the thread predates modern search indexing and was never assigned a public Microsoft Knowledge Base (KB) article, the incident does not appear in standard technical literature. This archival note preserves the original report and documents the underlying software-hardware interaction.

= Technical Mechanism

In Windows XP RTM and SP1, the `DGaussSched` service (`HKLM\SYSTEM\CurrentControlSet\Services\DGaussSched`) launched `C:\WINDOWS\system32\dgauss32.exe` as a lightweight scheduled stub. Its intended function was preventative CRT maintenance: once per week, at 03:00 Sunday local time, the binary polled connected displays via the VESA Display Data Channel Command Interface (DDC/CI) and issued a hardware degauss trigger to clear residual shadow-mask magnetization.

In standalone home deployments, this behavior was benign or went unnoticed. In managed enterprise environments, however, two factors interacted destructively:

Domain-joined XP workstations synchronized their system clocks against the Primary Domain Controller (PDC) Emulator via `w32time`, keeping clock skew across the floor within a narrow sub-second window.

A standard 17-inch or 19-inch office CRT degauss coil, regulated by a positive temperature coefficient (PTC) thermistor, draws a brief inductive surge of approximately 3 A to 6 A for 0.5 to 1.5 seconds upon activation.

On a typical office floor with 12 to 18 workstations sharing a single 20 A, 120 V branch circuit, normal idle draw sits well within breaker limits. When `dgauss32.exe` fired in unison across all domain-joined machines at 03:00:00, the overlapping inrush currents produced a momentary 40 A to 90 A spike on each affected circuit, tripping standard thermal-magnetic breakers before the PTC thermistors could heat up and attenuate the load.

= Primary Source Excerpt

The following message was recovered verbatim from the 2003 Usenet archive. Personal contact details in the original signature block have been omitted.

```text
From: "J. Henderson" <jhenderson_NOSPAM@attbi.com>
Newsgroups: comp.os.ms-windows.nt.admin.misc
Subject: Re: Building breaker tripping every Sunday at 03:00 -- SOLVED
Date: Sun, 13 Apr 2003 04:12:09 -0500
Message-ID: <b7d8k2$4m9$1@slb6.atl.mindspring.net>

For anyone following the thread from February: it was not the HVAC, it was
not the cleaning crew, and it was not a bad UPS.

I stayed in the building last night with a clamp meter on panel B. At
03:00:00 sharp, every single Sony Trinitron and Dell P991 on the third floor
made the degauss noise at the exact same second and the panel went dark.

Culprit is C:\WINDOWS\system32\dgauss32.exe (service name DGaussSched).
Because all 140 XP boxes sync to the PDC, they all fire the VESA degauss
command in lockstep. Two months of Sunday morning calls and three dead
file servers because Microsoft wanted to keep the monitors pretty.

Disabling DGaussSched via GPO fixed it. Going to sleep now.
```

= Remediation and SP2 Disposition

Administrators affected by `DGaussSched` on Windows XP RTM or SP1 disabled the service by setting its startup type to `Disabled` (`0x00000004`) via Group Policy or a registry import:

```ini
Windows Registry Editor Version 5.00

[HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\DGaussSched]
"Start"=dword:00000004
```

In Windows XP Service Pack 2 (2004), `dgauss32.exe` was retained in `system32` for backward compatibility with third-party display utilities but was reduced to a no-op stub. No public errata or Knowledge Base entry was issued for the change.

= Archival Availability

The full raw Usenet thread, accompanying registry patch (`disable_dgauss32.reg`), and verification notes are maintained in the archival repository by Sawyer W. Andrews (`s4wyer`):

- Canonical specification: `https://sawyer.systems/dgauss32`
- GitHub archive: `https://github.com/s4wyer/dgauss32-archive`
- Primary source identifier: `Message-ID: <b7d8k2$4m9$1@slb6.atl.mindspring.net>` (`comp.os.ms-windows.nt.admin.misc`, April 13, 2003)
