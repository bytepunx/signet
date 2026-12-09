---
id: S-0073
type: story
nature: remediation
title: "The Go, Python, Rust, C#, and Elixir clients keep using a connection after the server's certificate on it has expired"
status: backlog
owner: alex
created: 2026-12-09T00:36:54Z
updated: 2026-12-09T00:36:54Z
transitions: []
tags: []
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
draft: true
---
# S-0073 The Go, Python, Rust, C#, and Elixir clients keep using a connection after the server's certificate on it has expired

## Goal

This story remediates [I-0047](../../../design/issues/I-0047-the-go-python-rust-c-and-elixir-clients-keep-using-a-connection-after-the.md), "The Go, Python, Rust, C#, and Elixir clients keep using a connection after the server's certificate on it has expired". The issue recommends no solution yet: propose one from its instances before building it.

## Acceptance criteria
- [ ] The cause I-0047 describes no longer occurs, with a test that reproduces it where one fits
- [ ] I-0047 is closed with `flai issue close I-0047 --reason` saying what fixed it

## Tasks

## Notes
