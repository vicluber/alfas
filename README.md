<p align="center">
  <a href="https://laravel.com" target="_blank">
    <img src="https://raw.githubusercontent.com/laravel/art/master/logo-lockup/5%20SVG/2%20CMYK/1%20Full%20Color/laravel-logolockup-cmyk-red.svg" width="400" alt="Laravel Logo">
  </a>
</p>

## Install:

1.  Make sure you have Docker and DDEV installed.
2.  Rename `sample-env` to `.env`.
3.  Run `ddev start`.
4.  Run `ddev exec php artisan migrate --seed`.
5.  Run `npm run dev`.

## Resetting the Database

In case you need to reset the database to start over, use:

```bash
ddev exec php artisan migrate:fresh --seed
```
