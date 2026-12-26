# UNMAINTAINED & UNOFFICIAL

This repository is not maintained and not officially supported by the GAP team. Use at your own risk.

## homebrew-gap

*Homebrew* (<http://brew.sh/>) is a package manager for macOS and Linux.
This is the Homebrew tap for GAP, which will install the latest
official GAP release and will attempt to build as many GAP packages
as possible.

To perform GAP Homebrew installation for the first time, call

    $ brew install gap-system/gap/gap

After successful installation, call

    $ gap

in the Terminal to start GAP.

To upgrade an existing GAP Homebrew installation, call

    $ brew upgrade gap-system/gap/gap

To test the GAP Homebrew installation, call

    $ brew test gap-system/gap/gap

## Publishing bottles

Pull requests that change the formula build bottles in CI. To publish them, do
not merge the pull request on GitHub: once CI passes, run the `brew pr-pull`
workflow with the pull request number. It pushes the commits, uploads the
bottles and closes the pull request.

## Credits

The initial formula for GAP has been provided by Alexey Muranov
and has been migrated to this repository after the deprecation of 
`homebrew-science` (<https://github.com/Homebrew/homebrew-science>).

Further credits go to Olexandr Konovalov, who migrated it, Ivan Andrus, Dima
Pasechnik, and all other
[contributors](https://github.com/gap-system/homebrew-gap/graphs/contributors).
