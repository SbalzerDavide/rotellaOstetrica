import {TranslocoGlobalConfig} from '@jsverse/transloco-utils';
    
const config: TranslocoGlobalConfig = {
  rootTranslationsPath: 'public/assets/i18n/',
  langs: [ 'it', 'en', 'es', 'fr', 'de', 'pt' ],
  defaultLang: 'it',
  keysManager: {}
};
    
export default config;