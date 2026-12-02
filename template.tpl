___INFO___

{
  "type": "TAG",
  "id": "cvt_temp_public_id",
  "version": 1,
  "securityGroups": [],
  "displayName": "MasLeads Website Visitors",
  "description": "Official MasLeads B2B website visitor identification tracker.",
  "categories": [
    "ANALYTICS",
    "MARKETING"
  ],
  "containerContexts": [
    "WEB"
  ]
}


___TEMPLATE_PARAMETERS___

[
  {
    "type": "TEXT",
    "name": "clientId",
    "displayName": "MasLeads Client ID",
    "simpleValueType": true,
    "valueValidators": [
      {
        "type": "NON_EMPTY"
      },
      {
        "type": "REGEX",
        "args": [
          "^[a-zA-Z0-9_-]{8,64}$"
        ]
      }
    ],
    "help": "Pega tu Client ID de MasLeads (disponible en Copiloto > Configuración > Visitantes web)."
  }
]


___SANDBOXED_JS_FOR_WEB_TEMPLATE___

const setInWindow = require('setInWindow');
const injectScript = require('injectScript');

const clientId = data.clientId;
const scriptUrl = 'https://s3.eu-west-1.amazonaws.com/track.masleads.es/script-v8.js';

setInWindow('masleadsConfig', {
  clientId: clientId
}, true);

injectScript(
  scriptUrl,
  data.gtmOnSuccess,
  data.gtmOnFailure,
  'masleads_tracker_v8'
);


___WEB_PERMISSIONS___

[
  {
    "instance": {
      "key": {
        "publicId": "inject_script",
        "versionId": "1"
      },
      "param": [
        {
          "key": "urls",
          "value": {
            "type": "LIST",
            "listItem": [
              {
                "type": "STRING",
                "string": "https://s3.eu-west-1.amazonaws.com/track.masleads.es/script-v8.js"
              }
            ]
          }
        }
      ]
    },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "access_globals",
        "versionId": "1"
      },
      "param": [
        {
          "key": "keys",
          "value": {
            "type": "LIST",
            "listItem": [
              {
                "type": "MAP",
                "mapKey": [
                  {
                    "type": "STRING",
                    "string": "key"
                  },
                  {
                    "type": "STRING",
                    "string": "read"
                  },
                  {
                    "type": "STRING",
                    "string": "write"
                  },
                  {
                    "type": "STRING",
                    "string": "execute"
                  }
                ],
                "mapValue": [
                  {
                    "type": "STRING",
                    "string": "masleadsConfig"
                  },
                  {
                    "type": "BOOLEAN",
                    "boolean": true
                  },
                  {
                    "type": "BOOLEAN",
                    "boolean": true
                  },
                  {
                    "type": "BOOLEAN",
                    "boolean": false
                  }
                ]
              }
            ]
          }
        }
      ]
    },
    "isRequired": true
  }
]


___TESTS___

scenarios:
- name: Sets masleadsConfig and injects tracker script
  code: |-
    const mockData = {
      clientId: '12345678-1234-1234-1234-1234567890ab'
    };

    let injectedUrl = null;
    mock('injectScript', (url, onSuccess, onFailure, cacheToken) => {
      injectedUrl = url;
      onSuccess();
    });

    runCode(mockData);

    assertApi('setInWindow').wasCalledWith('masleadsConfig', {
      clientId: '12345678-1234-1234-1234-1234567890ab'
    }, true);
    assertThat(injectedUrl).isEqualTo('https://s3.eu-west-1.amazonaws.com/track.masleads.es/script-v8.js');
    assertApi('gtmOnSuccess').wasCalled();


___NOTES___

Official MasLeads Website Visitors tag template.
Requires script-v8.js to read window.masleadsConfig.clientId as fallback when data-clientid attribute is not present.
