---
layout: post
title:  Converting a POSIX timezone string to a TZif2 (zonefile)
date:   2025-07-28 23:11:27 +0200
categories: [timezones, posix, tzfile, tzif2, zoneinfo, tzset, zonefile, olson, timezone]
comments: true
---

Some time ago, I was met with an assignment at work - on our Linux-running embedded devices,
we had a user-facing GUI enabling the user to select
time zone by entering the so-called [POSIX timezone string][2] (heavily used
for example with [TZ][2] environmental variable).

Since the dawn of times, we offered our users to set timezone by setting their own POSIX timezone string
and everyone got used to it. But this also caused, that only our main application process
(which handles, among many other things, the timezone settings) knew about this timezone.

The rest of the Linux operating system was still running `UTC+0`, because it's quite hard to
update `TZ` environmental variable in all processess inside a running system (or, strictly speaking,
it *cannot* be done using reasonable approach).

The whole situation with timezones not being handled consistently in the whole system was caused historically -
our first devices were baremetals and on them, only our application and nothing else was running.

But what we actually needed was a `zonefile` (yes, one of the complicated files
in `/usr/share/zoneinfo`), because we wanted to set the timezone universally and for the whole operating system (Linux),
and that is best done with zonefiles and creating a symlink from `/etc/localtime` to the correct zoneinfo file.

```sh
/etc/localtime -> /usr/share/zoneinfo/Europe/Prague
```

The situation so far became obvious fairly quickly. Therefore, the next step is Googling "how to convert posix timezone
string to zoneinfo file" (or "how to convert posix timezone string to tzfile").

Surprisingly, __you will not get any satisfying or working answer! This is
one of the few shocking cases of a simple question not having a readily
available answer on Google!__

You can find a discussion or two regarding the opposite problem,
but I was __unable to find a helpful enough information on these topics (no matter the direction)!__

I started to study the `tzfile` file structure ([man 5 tzfile][3]) format
and after some unsuccesful attempts (including trying to quickly put together a Python one-liner to generate the file, which also didn't work), I finally ended up with a solution which works.

<!-- more -->

## POSIX timezone string

The POSIX timezone string is a human-readable single line string which contains information about shift with respect to UTC,
shift with respect to UTC during Daylight Saving Time[1] and about when does the Daylight Saving Time starts and stops.

For example, take this POSIX timezone string suitable for the Czech Republic:

```sh
CET-1CEST,M3.5.0,M10.5.0/3.
```

Here:

1. `CET-1` - the timezone is named `CET` (this is what various programs will display as the name of the timezone) and you need to subtract
one from your local time to arrive to UTC, in other words, you are one hour ahead of UTC (so you're `UTC+1`). Yes, this is a "bit" misleading.
2. `CEST` - this is actually `CEST+O` and it means that when Daylight Saving Time is active, you are considered to be in a `CEST` timezone
(Central European Saving Time) and it's offset from UTC is zero.
3. The rest - `M3.5.0,M10.5.0/3` - is information about when Daylight Saving Time starts/stops during the year.

>`Mm.w.d` specifies day d
>(0 <= d <= 6) of week w (1 <= w <= 5) of month m (1 <= m <= 12). Week 1 is the first week in which day d occurs and week 5 is the last week
>in  which day d occurs.  Day 0 is a Sunday.
>
> This is not the only allowed format to come in part 3 of the timezone string, but all formats represent the day of start/end of the
> Daylight Saving Time.
>
> The POSIX timezone string is completely described in [man 3 tzset][2].

## Zonefile (tzfile or `TZif`), also known as Olson file

"Olson files" or zonefiles are those files in `/usr/share/zoneinfo` subfolders. These files serve a similar goal;
to __store timezone and time transitions-related data__. These are regular binary files, having a full blown structure and everything.

{% capture header %}
POSIX timezone strings vs. TZif files
{% endcapture %}
{% capture supertext %}
__TZif files__ store the full history of time and all time leaps/changes/transitions as they happened/are planned to happen
in the history/future.

__POSIX timezone strings__, on the other hand, can only store a single time offset with regards to UTC and Daylight Saving Time for RIGHT NOW.

Basically (simplified just a litle bit), you can imagine a POSIX timezone string to be equivalent to a single entry in a TZif file.
Therefore, POSIX timezone strings are a proper subset of TZif files.
{% endcapture %}

{% include trivia.html content=supertext header=header %}

Creating these files normally requires a compiler ([zic][6]) and they are binary (human unreadable).
The compiler takes huge files on the input, which contain definitions of rules for big part of the world (you can find
the giant definition files by extracting the archive on the [Time Zone Database][7] website - there is a definition
file for each part of the world, like `Europe`, `Asia`, `Africa` etc.).

{% capture supertext %}
The following code is the whole excerpt for the Czech Republic from the official (but non-authoritative) server `tzdb`.
{% endcapture %}

{% include trivia.html
   header="Zone file containing Prague"
   content=supertext
%}

```sh
# Czech Republic (Czechia)
# Slovakia
#
# From Ivan Benovic (2024-01-30):
# https://www.slov-lex.sk/pravne-predpisy/SK/ZZ/1946/54/
# (This is an official link to the Czechoslovak Summer Time Act of
# March 8, 1946 that authorizes the Czechoslovak government to set the
# exact dates of change to summer time and back to Central European Time.
# The act also implicitly confirms Central European Time as the
# official time zone of Czechoslovakia and currently remains in force
# in both the Czech Republic and Slovakia.)
# https://www.psp.cz/eknih/1945pns/tisky/t0216_00.htm
# (This is a link to the original legislative proposal dating back to
# February 22, 1946. The accompanying memorandum to the proposal says
# that an advisory committee on European railroad transportation that
# met in Brussels in October 1945 decided that the change of time
# should be carried out in all participating countries in a strictly
# coordinated manner....)
#
# From Paul Eggert (2024-01-30):
# The source for Czech data is: Kdy začíná a končí letní čas.
# https://kalendar.beda.cz/kdy-zacina-a-konci-letni-cas
# Its main text disagrees with its quoted sources only in 1918,
# where the main text says spring and autumn transitions
# occurred at 02:00 and 03:00 respectively (as usual),
# whereas the 1918 source "Oznámení o zavedení letního času v roce 1918"
# says transitions were at 01:00 and 02:00 respectively.
# As the 1918 source appears to be a humorous piece, and it is
# unlikely that Prague would have disagreed with its neighbors by an hour,
# go with the main text for now.
#
# We know of no English-language name for historical Czech winter time;
# abbreviate it as "GMT", as it happened to be GMT.
#
# Rule NAME FROM TO - IN ON AT SAVE LETTER/S
Rule Czech 1945 only - Apr Mon>=1 2:00s 1:00 S
Rule Czech 1945 only - Oct  1 2:00s 0 -
Rule Czech 1946 only - May  6 2:00s 1:00 S
Rule Czech 1946 1949 - Oct Sun>=1 2:00s 0 -
Rule Czech 1947 1948 - Apr Sun>=15 2:00s 1:00 S
Rule Czech 1949 only - Apr  9 2:00s 1:00 S
# Zone NAME  STDOFF RULES FORMAT [UNTIL]
Zone Europe/Prague 0:57:44 - LMT 1850
   0:57:44 - PMT 1891 Oct    # Prague Mean Time
   1:00 C-Eur CE%sT 1945 May  9
   1:00 Czech CE%sT 1946 Dec  1  3:00
# Vanguard section, for zic and other parsers that support negative DST.
   1:00 -1:00 GMT 1947 Feb 23  2:00
# Rearguard section, for parsers lacking negative DST; see ziguard.awk.
#   0:00 - GMT 1947 Feb 23  2:00
# End of rearguard section.
   1:00 Czech CE%sT 1979
   1:00 EU CE%sT

```

You can see the description of `TZif` file format either directly in the [RFC 8536][4], or on the man page [man 5 tzfile][3].

### Structure of `TZif`

1. __44 bytes__
    1. "__TZif__" - magic bytes, identifying the file as a *timezone information file*. (__4 bytes__)
    2. ASCII byte identifying a version/format of the file. There are currently versions `NIL` ("1"), `2`, `3` and `4`.
        - Version `2` is the "standard" one (one might say default).\
        People should refrain from using higher versions unless technically required and `3` and `4` only offer
        one or two very small additional features,
        At the same time, the first version - `NIL` - should never be used unless required, so that leaves us with `2`
        for all common use cases.
    3. __15-bytes padding__ - must be zero, reserved for the future
    3. ...more variables...
2. __Content (the rest)__

The interesting thing about `TZif2` (version 2) is that adds another header + content, and in this content, it is possible
to specify a `POSIX timezone string`! This string *will be used to handle instants after the last transition time stored
in the file or for all instants if the file has no transitions*.

Here comes the genius idea - __based on the documentation, it should be possible to create a `TZif2` file which has the same
effect as a specific `POSIX timezone string`. The only challenge is to correctly generate the `TZif2` file__.

And the answer is __yes, it can be generated and it is working__.

## Generating a `TZif2` file from a `POSIX timezone string`

I will not go into detail over how to/why fill the specific members of the `TZif2` structures the way I did, because this article is already taking me
more time than I wanted.

In our case, we have implemented a C99 function which takes a `POSIX timezone string` as a `const char*` parameter and generates a new `TZif2` file for it,
eventually changing the `/etc/localtime` link to point to this new `TZif2` file.

After this is done, it is necessary to call `tzset()`, because otherwise the original value of `TZ` variable was cached everywhere and
the change of `/etc/localtime` symlink wasn't noticed by anyone.

### Generating the `TZif2` file

## Interesting facts I discovered during development

During the development, I've discovered a number of interesting information, Except for the fact how do timezones actually work, it was nice
to see the meaning of POSIX timezone strings and the timezone files.

{% capture supertext %}
Troll research station operated by Norway is the only location in the world, where time changes four times a year.
{% endcapture %}

{% include trivia.html header="Troll (Norwegian research station)" content=supertext %}

## Suggested reading

I came accross this nice short article named [POSIX and Olson time zone formats][5] which describes in basic terms the differences between
the POSIX timezone string and the Olson string.

[1]: https://en.wikipedia.org/wiki/Daylight_saving_time
[2]: https://www.man7.org/linux/man-pages/man3/tzset.3.html
[3]: https://www.man7.org/linux/man-pages/man5/tzfile.5.html
[4]: https://datatracker.ietf.org/doc/html/rfc8536"
[5]: ../assets/documents/tzposix.pdf
[6]: https://man7.org/linux/man-pages/man8/zic.8.html
[7]: https://www.iana.org/time-zones