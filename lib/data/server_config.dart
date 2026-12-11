// These three are public: they are in every copy of the app and name the
// project. The server's access rules protect the data.

const projectUrl = 'https://cornsmvsjvgrzjtqokmu.supabase.co';
const projectPublicKey = 'sb_publishable_sWQw-YTu4rMWOt00lztOhA_sofe3mIg';
const googleWebClientId =
    '46117249823-8p4pumfvp0t6rc81bthbp8pjihdt0rdp.apps.googleusercontent.com';

/// Where the browser returns to on Windows. It must be in the project's list
/// of redirect URLs.
const browserReturnPort = 43110;
const browserReturnUrl = 'http://localhost:$browserReturnPort/';
