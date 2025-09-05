import { mount2faAuthentication } from '~/authentication/mount_2fa';
import { initPasswordInput } from '~/authentication/password';
import { initVueWebauthnPasskeyAuthenticate } from '~/authentication/webauthn';
import SigninTabsMemoizer from '~/pages/sessions/new/signin_tabs_memoizer';

mount2faAuthentication();
initPasswordInput();
initVueWebauthnPasskeyAuthenticate();

new SigninTabsMemoizer(); // eslint-disable-line no-new
