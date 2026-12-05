# DilaMart: a secure AWS online shop

DilaMart is my #CloudwithDila portfolio project: an online shop
where buyers see and order products.

**Status:** planning. Nothing is deployed on AWS yet.

## The problem

A shop running on one server can slow down when many buyers visit,
and stop completely if that server fails. Weak password protection,
manual changes, no alerts and untested backups add more risk.

## What I want to build

A shop that stays available, handles busy periods, protects
passwords, automates changes, sends alerts and has tested backups.

## My targets (not yet tested)

- 95 of 100 requests answered within half a second,
  at 20 requests per second
- Orders working again within 3 minutes of a database failover
- Restore within 60 minutes, losing about 5 minutes of data at most
- An alarm within 5 minutes of a serious fault

## Not included

Real payments, buyer login, a mobile app and a second AWS Region.

## Tools I plan to use

AWS, Terraform, Docker and GitHub Actions.
