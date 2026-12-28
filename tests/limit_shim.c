#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>

/* Перехватывает вызовы из libkickerplugin.so и записывает аргумент лимита.
 * Испытательная обвязка: в рабочее окружение не устанавливается. */

/* Реальная библиотека загружена локально (RTLD_LOCAL), поэтому RTLD_NEXT
 * не находит символы. Берём их из явного хэндла. */
static void *statslib(void)
{
    static void *h = NULL;
    if (!h)
        h = dlopen("libPlasmaActivitiesStats.so.1", RTLD_LAZY);
    return h;
}

static int fwd_failed_logged = 0;

static void logline2(const char *what, int v, const void *self, const void *caller, int before, int after)
{
    const char *path = getenv("LIMIT_LOG");
    if (!path || !*path)
        return;
    int fd = open(path, O_WRONLY | O_CREAT | O_APPEND, 0644);
    if (fd < 0)
        return;
    char buf[320];
    int n = snprintf(buf, sizeof(buf),
                     "%s arg=%d (0x%x) d->limit before=%d after=%d self=%p caller=%p\n",
                     what, v, (unsigned)v, before, after, self, caller);
    if (n > 0)
        (void)!write(fd, buf, (size_t)n);
    close(fd);
}

static void logline(const char *what, int v, const void *self, const void *caller)
{
    const char *path = getenv("LIMIT_LOG");
    if (!path || !*path)
        return;
    int fd = open(path, O_WRONLY | O_CREAT | O_APPEND, 0644);
    if (fd < 0)
        return;
    char buf[256];
    int n = snprintf(buf, sizeof(buf), "%s value=%d (0x%x) caller=%p self=%p pid=%d\n",
                     what, v, (unsigned)v, (void *)caller, (void *)self, (int)getpid());
    if (n > 0)
        (void)!write(fd, buf, (size_t)n);
    close(fd);
}

/* KActivities::Stats::Terms::Limit::Limit(int)  -- C1 возвратная метка */
void _ZN11KActivities5Stats5Terms5LimitC1Ei(void *self, int v)
{
    static void (*real)(void *, int) = NULL;
    if (!real)
        real = (void (*)(void *, int))dlsym(statslib(), "_ZN11KActivities5Stats5Terms5LimitC1Ei");
    if (!real && !fwd_failed_logged) { fwd_failed_logged = 1; logline("FORWARD_FAILED Limit C1", 0, NULL, NULL); }
    logline("Terms::Limit::Limit(int)", v, self, __builtin_return_address(0));
    if (real)
        real(self, v);
}

/* KActivities::Stats::Terms::Limit::Limit(int)  -- C2 (базовый подобъект) */
void _ZN11KActivities5Stats5Terms5LimitC2Ei(void *self, int v)
{
    static void (*real)(void *, int) = NULL;
    if (!real)
        real = (void (*)(void *, int))dlsym(statslib(), "_ZN11KActivities5Stats5Terms5LimitC2Ei");
    logline("Terms::Limit::Limit(int)[C2]", v, self, __builtin_return_address(0));
    if (real)
        real(self, v);
}

/* KActivities::Stats::Query::setLimit(int) -> Query& (возврат передаём как есть) */
void *_ZN11KActivities5Stats5Query8setLimitEi(void *self, int v)
{
    static void *(*real)(void *, int) = NULL;
    if (!real)
        real = (void *(*)(void *, int))dlsym(statslib(), "_ZN11KActivities5Stats5Query8setLimitEi");
    if (!real && !fwd_failed_logged) { fwd_failed_logged = 1; logline("FORWARD_FAILED setLimit", 0, NULL, NULL); }
    void *d = *(void **)self;
    int before = d ? *(int *)((char *)d + 0x98) : -1;
    void *ret = real ? real(self, v) : NULL;
    int after = d ? *(int *)((char *)d + 0x98) : -1;
    logline2("Query::setLimit(int)", v, self, __builtin_return_address(0), before, after);
    return ret;
}