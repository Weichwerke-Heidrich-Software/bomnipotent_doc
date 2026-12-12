+++
title = "Vulnerabilities"
slug = "vulnerabilities"
weight = 30
description = "Learn how to list known vulnerabilities affecting a product using BOMnipotent Client and understand the output details, including CVSS, TLP, and CSAF."
+++

## List

To display a list of known vulnerabilities accessible to you, call:

{{< example vuln_list >}}

For even more details, add the "--full" flag:

{{< example "vuln_list_full" "1.5.0" >}}

The output contains an ID for the vulnerability, a description, and a [CVSS value](https://www.first.org/cvss/) and/or severity if available. It also contains a [TLP Classification](https://www.first.org/tlp/) derived from that of the affected product, and ideally a [CSAF Assessment](https://www.csaf.io/) by the vendor.

## Triage

The list can be filtered by name and/or version of the affected product:

{{< example vuln_filtered_list >}}

It is also possible to show only vulnerabilities with a minimal severity:

{{< example "min_rating" "1.7.0" >}}

Instead of a severity rating you can use a CVSS score here:

{{< example "min_score" "1.7.0" >}}

> If the vulnerability has a rating as well as a score, the input type (rating or score) decides, which value is used for the comparison. If only one of the two is stored and it is a different kind than the input, then it is converted according to the [CVSS v4.0 Ratings Table](https://nvd.nist.gov/vuln-metrics/cvss) before comparison.

To display only those vulnerabilities that are not yet covered by a CSAF advisory, call:

{{< example vuln_list_unassessed >}}

The behaviour here is special: If there are any unassessed vulnerabilities, the client will return an error code. This is meant to ease the integration with scripts that regularly check for new vulnerabilities, as is for example described in the [section about CI/CD]({{% relref "/integration/040_ci-cd" %}}).

Listing only vulnerabilities that have an advisory is also possible, but does not exhibit any special client behaviour:

{{< example vuln_list_unassessed_false >}}

The CSAF document is a crucial part of vulnerability handling, because it tells you, the user of the product, how you should react to this supply chain vulnerability. Read the [next section]({{% relref "/client/consumer/040_csaf-docs" %}}) to find out how to access them.

## Existence

{{< exist-subcommand-en >}}

{{< example vuln_exist >}}

## Analyze

Running the command "vulnerability analyze" and providing it with one or more file paths to valid CycloneDX files displays the (combined) vulnerabilities of these BOMs:

{{< example "vuln_analyze" "1.2.0" >}}
