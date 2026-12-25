#!/usr/bin/env node

import { readFileSync, writeFileSync, existsSync } from 'fs'
import { readdir, unlink } from 'node:fs/promises';
import { styleText } from 'node:util'
import { parseStringPromise } from 'xml2js'
import { dirname, basename, extname, join } from 'path'
import { fileURLToPath } from 'url'

const __dirname = dirname(fileURLToPath(import.meta.url))

const destDir = `${__dirname}/../lib/l10n`

const sourcePath = `${__dirname}/../translation/source`
const translationPath = `${__dirname}/../translation/dest`

// selection of translation modules to include
const modules = [
  // mobile is the only module managed by this project (of which we can edit the source)
  'mobile',
  // below are modules from lishogi
  'activity',
  'arena',
  'article',
  'coach',
  'contact',
  'coordinates',
  'learn',
  'patron',
  'perfStat',
  'pieces',
  'preferences',
  'puzzle',
  'puzzleTheme',
  'search',
  'settings',
  'site',
  'storm',
  'streamer',
  'study',
  'team',
  'tfa',
]

// list of keys (per module) to include in the ARB file
// If a module is not listed here, all keys will be included
const whiteLists = {
  'article': [
    'articles',
    'recentArticles',
    'bestArticles',
    'likedArticles',
    'articlesWrittenByX',
    'translator',
    'noneYet',
    'categoryAll',
    'categoryOfficial',
    'categoryAnalysis',
    'categoryCulture',
    'categoryEvents',
    'categoryGuides',
    'categoryLishogi',
    'categorySoftware',
    'categoryVariants',
    'discuss',
    'failedToSaveLike',
  ],
  'coach': ['alphabetical'],
  'contact': ['contact', 'contactLishogi'],
  'patron': ['donate', 'lishogiPatron', 'becomePatron'],
  'pieces': [
    'pawn',
    'lance',
    'knight',
    'silver',
    'gold',
    'bishop',
    'rook',
    'king',
    'tokin',
    'promotedlance',
    'promotedknight',
    'promotedsilver',
    'horse',
    'dragon',
  ],
  'search': ['search'],
  'streamer': ['lishogiStreamers'],
  'team': ['battleOfXTeamsYLeaders', 'nbMembers', 'pickYourTeam', 'whichTeam'],
  'tfa': ['twoFactorAuth', 'authenticationCode', 'openAppToViewCode'],
}

// list of keys (per module) to exclude from the ARB file
// Used when a module key cannot be a getter in Dart, or would collide with another one once prefixed
const blackLists = {
  // a reserved word
  'site': ['default'],
  // `learn.menu` would become `learnMenu`, overwriting `site.learnMenu`
  'learn': ['menu'],
}

// The number that selects the form of a plural is its first argument, except in these ones.
const pluralArguments = {
  'activityRankedInTournament': 3,
  'xGetsNbMoreSeconds': 2,
}

// Order of locales with variants matters: the fallback must always be first
// eg: 'pt-PT' is before 'pt-BR'
// Note that 'en-GB' is omitted here on purpose because it is the locale used in template ARB.
const locales = [
  'af-ZA',
  'ar-SA',
  'be-BY',
  'ca-ES',
  'cs-CZ',
  'da-DK',
  'de-DE',
  'el-GR',
  'en-US',
  'es-ES',
  'fa-IR',
  'fi-FI',
  'fr-FR',
  'gl-ES',
  'he-IL',
  'hi-IN',
  'hu-HU',
  'id-ID',
  'it-IT',
  'ja-JP',
  'ko-KR',
  'lt-LT',
  'nb-NO',
  'nl-NL',
  'pl-PL',
  'pt-PT',
  'pt-BR',
  'ro-RO',
  'ru-RU',
  'sr-SP',
  'sv-SE',
  'th-TH',
  'tl-PH',
  'tr-TR',
  'uk-UA',
  'vi-VN',
  'zh-CN',
  'zh-TW',
]

async function main() {
  const template = await generateTemplateARB()

  await generateTranslationARB(template)
}

main()

// --

// The files of lishogi can still have translations of keys that were removed from the source: only
// the keys of the template are written.
async function generateTranslationARB(template) {
  // load all translations into a single object
  const translations = {}
  for (const module of modules) {
    const xml = await loadXml(locales, module)
    for (const locale in xml) {
      try {
        const trans = transformTranslations(xml[locale], locale, module)
        translations[locale] = {
          ...translations[locale],
          ...Object.fromEntries(Object.entries(trans).filter(([key]) => key in template))
        }
      } catch (e) {
        console.error(e)
      }
    }
  }

  // remove all existing translations files, because the write logic needs it
  for (const file of await readdir(destDir)) {
    if (basename(file) !== 'app_en.arb' && extname(file) === '.arb') {
      await unlink(join(destDir, file))
    }
  }

  // write translations, one file per locale
  Object.keys(translations).forEach(locale => {
    const parts = locale.split('-')
    const lang = parts[0]
    const country = parts[1]
    const file = `${destDir}/app_${lang}.arb`
    try {
      // the lang already exists, it means the locale is a variant, we'll specify the country code
      // en-US is an exception because en-GB is the template file
      if (existsSync(file) || locale === 'en-US') {
        writeTranslations(`${destDir}/app_${lang}_${country}.arb`, translations[locale])
      } else {
        writeTranslations(file, translations[locale])
      }
    } catch (e) {
      console.error(e)
      console.error(styleText('red', `Could not write translations for ${styleText('bold', locale)}, skipping...`))
    }
  })
}

async function generateTemplateARB() {
  // load en-GB and make ARB template file
  console.log(styleText('blue', 'Writing template file...'))
  const template = {}
  for (const module of modules) {
    const xml = await loadXml(['en-GB'], module)
    for (const locale in xml) {
      const trans = transformTranslations(xml[locale], locale, module, true)
      template[locale] = {
        ...template[locale],
        ...trans
      }
    }
  }
  writeTranslations(`${destDir}/app_en.arb`, template['en-GB']);
  console.log(styleText('green', '   Template file successfully written.'))
  return template['en-GB']
}

function loadTranslations(module, locale) {
  if (locale === 'en-GB')
    return parseStringPromise(
      readFileSync(`${sourcePath}/${module}.xml`, 'utf8').replace(/\r\n/g, '\n').replace(/\r/g, '\n')
    )
  else
    return parseStringPromise(
      readFileSync(`${translationPath}/${module}/${locale}.xml`, 'utf8').replace(/\r\n/g, '\n').replace(/\r/g, '\n')
    )
}

// In lila strings a percent sign is escaped with a double percent sign.
// Braces are removed: ARB messages reserve them for placeholders.
function unescape(str) {
  return str.replace(/[{}]/g, '').replace(/\\n/g, '\n').replace(/\\"/g, '"').replace(/\\'/g, '\'').replace(/%%/g, '%')
}

function fixKey(str, module) {
  const fixed = str.replace(/\./g, '_')
  if (module !== 'site') {
    return module + capitalize(fixed)
  }
  return fixed
}

function capitalize(string) {
  return string.charAt(0).toUpperCase() + string.slice(1);
}

function transformTranslations(data, locale, module, makeTemplate = false) {
  if (!(data && data.resources && data.resources.string)) {
    throw `Missing translations in module ${module} and locale ${locale}`
  }

  if (whiteLists[module]) {
    const whiteList = whiteLists[module]
    const filtered = data.resources.string.filter((stringElement) => whiteList.includes(stringElement.$.name))
    data.resources.string = filtered

    const pluralFiltered = data.resources.plurals?.filter((plural) => whiteList.includes(plural.$.name))
    data.resources.plurals = pluralFiltered
  }

  if (blackLists[module]) {
    const blackList = blackLists[module]
    data.resources.string = data.resources.string.filter((stringElement) => !blackList.includes(stringElement.$.name))
    data.resources.plurals = data.resources.plurals?.filter((plural) => !blackList.includes(plural.$.name))
  }

  const transformed = {}

  for (const stringElement of data.resources.string) {
    const string = unescape(stringElement._)
    const transKey = fixKey(stringElement.$.name, module)
    if (RegExp('%s', 'g').test(string)) {
      transformed[transKey] = string.replace(/%s/g, '{param}')
      if (makeTemplate) {
        transformed[`@${transKey}`] = {
          placeholders: {
            param: {
              type: 'String'
            }
          }
        }
      }
    } else if (/%\d\$s/.test(string)) {
      transformed[transKey] = string
      const regexp = /%(\d)\$s/g
      let result
      const params = []
      while ((result = regexp.exec(string)) !== null) {
        const param = `param${result[1]}`
        params.push(param)
        transformed[transKey] = transformed[transKey].replace(result[0], `{${param}}`)
      }
      if (makeTemplate) {
        const placeholders = {}
        for (const param of params) {
          placeholders[param] = { type: 'String' }
        }
        transformed[`@${transKey}`] = { placeholders }
      }
    } else {
      transformed[transKey] = string
    }
  }

  for (const plural of (data.resources.plurals || [])) {
    const placeholders = {
      count: { type: 'int' }
    };
    const transKey = fixKey(plural.$.name, module)
    const countIndex = pluralArguments[transKey] ?? 1
    let pluralString = '{count, plural,'

    plural.item.forEach((child) => {
      const transformedString = unescape(child._)
        .replace(/%s/g, '{count}')
        .replace(/%(\d)\$s/g, (_, index) => {
          if (Number(index) === countIndex) return '{count}'
          const param = `param${index}`
          placeholders[param] = { type: 'String' }
          return `{${param}}`
        })
      const quantity = child.$.quantity === 'zero' ? '=0' :
        child.$.quantity === 'one' ? '=1' :
          child.$.quantity === 'two' ? '=2' :
            child.$.quantity
      pluralString += ` ${quantity}{${transformedString}}`
    })
    pluralString += '}'
    transformed[transKey] = pluralString
    if (makeTemplate) {
      transformed[`@${transKey}`] = { placeholders }
    }
  }

  return transformed
}

function writeTranslations(where, data) {
  console.log(styleText('blue', `Writing to ${where}`))
  writeFileSync(where, JSON.stringify(data, null, 2))
}

async function loadXml(localesToLoad, module) {
  const sectionXml = {}
  for (const locale of localesToLoad) {
    console.log(styleText('blue', `Loading translations for ${styleText('bold', locale)}...`))
    try {
      sectionXml[locale] = await loadTranslations(module, locale)
    } catch (error) {
      // A translation may be missing, but not the source, nor may a file be malformed.
      if (locale === 'en-GB' || error.code !== 'ENOENT') throw error
      console.warn(styleText('yellow', `Could not load ${module} translations for locale: ${locale}`))
    }
  }
  return sectionXml
}
