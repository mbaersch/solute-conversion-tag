___TERMS_OF_SERVICE___

By creating or modifying this file you agree to Google Tag Manager's Community
Template Gallery Developer Terms of Service available at
https://developers.google.com/tag-manager/gallery-tos (or such other URL as
Google may provide), as modified from time to time.


___INFO___

{
  "type": "TAG",
  "id": "cvt_temp_public_id",
  "version": 1,
  "securityGroups": [],
  "displayName": "Solute Conversion Tracking",
  "categories": [
    "CONVERSIONS",
    "UTILITY"
  ],
  "brand": {
    "id": "mbaersch",
    "displayName": "mbaersch",
    "thumbnail": "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAMAAABEpIrGAAAAY1BMVEUAAAD4rwD3rgD/tAD/twD3rwD3rgD4rwD4rgD4rwD3rwD/sgD4rgD4rwD3rwD4rwD3rwD6sAD5sAD6rgD3rwD3rwD3rgD4rwD4rwD4rwD4sQD3sgD3rgD4rwD6rwD/qgD4rwBqzhCrAAAAIHRSTlMAtcAKBuzq9tLOyRfWrKaeYltUPOXLwZeSaU0h5kYzEjR1BxUAAAC9SURBVDjL7dHJEoMgEATQjoAb7ltcssz/f2VqxDImApdc8y4cumscAcazKpOQdmE6PnDUKDrp2z0WBVmVYstjckgkWE5GNwS7bZ+C85pYNGkcyNqMbQCx7hcv+CLXwTeBhk+lcSIzTmaUfFQ42b59RcwLSFjIiH8EvG8Kq5TvFDznAqsLZ//CzwX/Vb8fy1Oo1ud2F7TiqHUWloyTDI6CniJisymo4NPQkZGDC26x8BcKAV+hvwPOgkrGFsYLFsczbltos6AAAAAASUVORK5CYII\u003d"
  },
  "description": "Track landingpages and conversions for Solute.",
  "containerContexts": [
    "WEB"
  ]
}


___TEMPLATE_PARAMETERS___

[
  {
    "type": "SELECT",
    "name": "tagType",
    "displayName": "Tag Type",
    "help": "Selects how this tag runs. 'Landingpage' should fire early on all entry pages: it reads the soluteclid click ID from the URL and stores the entry URL in localStorage, which is required for attribution. 'Conversion' fires on the purchase confirmation and reports the sale against the stored click.",
    "macrosInSelect": false,
    "selectItems": [
      {
        "value": "landing",
        "displayValue": "Landingpage"
      },
      {
        "value": "conversion",
        "displayValue": "Conversion"
      }
    ],
    "simpleValueType": true
  },
  {
    "type": "GROUP",
    "name": "grpConversion",
    "displayName": "Conversion Data",
    "groupStyle": "NO_ZIPPY",
    "subParams": [
      {
        "type": "TEXT",
        "name": "value",
        "displayName": "Value",
        "simpleValueType": true,
        "help": "Net order value as defined by solute: the goods total without VAT and without shipping. Do not enter the gross total including shipping.",
        "valueValidators": [
          {
            "type": "NON_EMPTY"
          }
        ],
        "defaultValue": 0
      },
      {
        "type": "TEXT",
        "name": "orderId",
        "displayName": "Order ID",
        "simpleValueType": true,
        "help": "A unique ID for the order (oid), used by solute to identify the purchase. solute recommends passing a hash of the order number rather than the raw value; plain text also works.",
        "valueValidators": [],
        "defaultValue": ""
      },
      {
        "type": "TEXT",
        "name": "factor",
        "displayName": "Factor (0 to 1)",
        "simpleValueType": true,
        "help": "Attribution factor: solute's share of the sale (0 to 1, max. 2 decimals). Default 1 means 100%. Use a value below 1 only when the same sale is credited proportionally to several partners.",
        "valueValidators": [
          {
            "type": "NON_EMPTY"
          },
          {
            "type": "DECIMAL"
          }
        ],
        "defaultValue": 1
      }
    ],
    "enablingConditions": [
      {
        "paramName": "tagType",
        "paramValue": "conversion",
        "type": "EQUALS"
      }
    ]
  }
]


___SANDBOXED_JS_FOR_WEB_TEMPLATE___

const sendPixel = require('sendPixel');
const encodeUriComponent = require('encodeUriComponent');
const getQueryParameters = require('getQueryParameters');
const makeInteger = require('makeInteger');
const getUrl = require('getUrl');
const getTimestampMillis = require('getTimestampMillis');
const localStorage = require('localStorage');
const Math = require('Math');

const pageUrl = getUrl();

if (data.tagType === "landing") {
  const soluteclid = getQueryParameters("soluteclid");
  if (soluteclid) {
    localStorage.setItem("soluteclid", getTimestampMillis() + " " + pageUrl);
    let url = "https://cmodul.solutenetwork.com/landing?url=" + encodeUriComponent(pageUrl);
    sendPixel(url, data.gtmOnSuccess, data.gtmOnFailure);      
  } else data.gtmOnSuccess(); 
} else {
  const soluteclid = localStorage.getItem("soluteclid");
  if (soluteclid) {
    const ttl = 1000*60*60*24*30;
    const parts = soluteclid.split(" ", 2);
    const timespan = getTimestampMillis() - makeInteger(parts[0]);
    if (parts[1] && timespan < ttl) {
      let url = "https://cmodul.solutenetwork.com/conversion" +
          "?val=" + encodeUriComponent(data.value||0) +
          "&oid=" + encodeUriComponent(data.orderId||"") +
          "&factor=" + encodeUriComponent(data.factor||1) +
          "&url=" + encodeUriComponent(parts[1]);
      sendPixel(url, data.gtmOnSuccess, data.gtmOnFailure);      
    } else {
      localStorage.removeItem("soluteclid");
      data.gtmOnSuccess();
    }
  } else data.gtmOnSuccess(); 
}


___WEB_PERMISSIONS___

[
  {
    "instance": {
      "key": {
        "publicId": "access_local_storage",
        "versionId": "1"
      },
      "param": [
        {
          "key": "keys",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 3,
                "mapKey": [
                  {
                    "type": 1,
                    "string": "key"
                  },
                  {
                    "type": 1,
                    "string": "read"
                  },
                  {
                    "type": 1,
                    "string": "write"
                  }
                ],
                "mapValue": [
                  {
                    "type": 1,
                    "string": "soluteclid"
                  },
                  {
                    "type": 8,
                    "boolean": true
                  },
                  {
                    "type": 8,
                    "boolean": true
                  }
                ]
              }
            ]
          }
        }
      ]
    },
    "clientAnnotations": {
      "isEditedByUser": true
    },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "send_pixel",
        "versionId": "1"
      },
      "param": [
        {
          "key": "allowedUrls",
          "value": {
            "type": 1,
            "string": "specific"
          }
        },
        {
          "key": "urls",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 1,
                "string": "https://cmodul.solutenetwork.com/*"
              }
            ]
          }
        }
      ]
    },
    "clientAnnotations": {
      "isEditedByUser": true
    },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "get_url",
        "versionId": "1"
      },
      "param": [
        {
          "key": "urlParts",
          "value": {
            "type": 1,
            "string": "any"
          }
        },
        {
          "key": "queriesAllowed",
          "value": {
            "type": 1,
            "string": "any"
          }
        }
      ]
    },
    "isRequired": true
  }
]


___TESTS___

scenarios:
- name: Landing with soluteclid stores the click and sends the landing pixel
  code: |-
    let stored, capturedUrl;
    const mockData = { tagType: 'landing' };
    mock('getUrl', () => 'https://shop.example/lp?soluteclid=abc123');
    mock('getQueryParameters', (name) => name === 'soluteclid' ? 'abc123' : undefined);
    mock('getTimestampMillis', () => 1700000000000);
    mockObject('localStorage', {
      getItem: () => null,
      setItem: (k, v) => { stored = { key: k, value: v }; },
      removeItem: () => {}
    });
    mock('sendPixel', (url, onSuccess, onFailure) => { capturedUrl = url; onSuccess(); });
    runCode(mockData);
    assertThat(stored.key).isEqualTo('soluteclid');
    assertThat(stored.value).isEqualTo('1700000000000 https://shop.example/lp?soluteclid=abc123');
    assertThat(capturedUrl).isEqualTo('https://cmodul.solutenetwork.com/landing?url=https%3A%2F%2Fshop.example%2Flp%3Fsoluteclid%3Dabc123');
    assertApi('sendPixel').wasCalled();
    assertApi('gtmOnSuccess').wasCalled();
- name: Landing without soluteclid does not store or send, but succeeds
  code: |-
    let setItemCalled = false;
    const mockData = { tagType: 'landing' };
    mock('getUrl', () => 'https://shop.example/lp');
    mock('getQueryParameters', () => undefined);
    mockObject('localStorage', {
      getItem: () => null,
      setItem: () => { setItemCalled = true; },
      removeItem: () => {}
    });
    mock('sendPixel', () => {});
    runCode(mockData);
    assertThat(setItemCalled).isEqualTo(false);
    assertApi('sendPixel').wasNotCalled();
    assertApi('gtmOnSuccess').wasCalled();
- name: Conversion with a fresh stored click sends the conversion pixel with params
  code: |-
    let capturedUrl;
    const now = 1700000000000;
    const mockData = { tagType: 'conversion', value: '49.90', orderId: 'hash-987', factor: '1' };
    mock('getUrl', () => 'https://shop.example/thank-you');
    mock('getTimestampMillis', () => now);
    mockObject('localStorage', {
      getItem: (k) => k === 'soluteclid' ? (now - 1000) + ' https://shop.example/lp?soluteclid=abc123' : null,
      setItem: () => {},
      removeItem: () => {}
    });
    mock('sendPixel', (url, onSuccess) => { capturedUrl = url; onSuccess(); });
    runCode(mockData);
    assertThat(capturedUrl).isEqualTo('https://cmodul.solutenetwork.com/conversion?val=49.90&oid=hash-987&factor=1&url=https%3A%2F%2Fshop.example%2Flp%3Fsoluteclid%3Dabc123');
    assertApi('sendPixel').wasCalled();
    assertApi('gtmOnSuccess').wasCalled();
- name: Conversion defaults empty value to 0 and empty factor to 1
  code: |-
    let capturedUrl;
    const now = 1700000000000;
    const mockData = { tagType: 'conversion', value: '', orderId: '', factor: '' };
    mock('getUrl', () => 'https://shop.example/thank-you');
    mock('getTimestampMillis', () => now);
    mockObject('localStorage', {
      getItem: () => (now - 1000) + ' https://shop.example/lp',
      setItem: () => {},
      removeItem: () => {}
    });
    mock('sendPixel', (url, onSuccess) => { capturedUrl = url; onSuccess(); });
    runCode(mockData);
    assertThat(capturedUrl).isEqualTo('https://cmodul.solutenetwork.com/conversion?val=0&oid=&factor=1&url=https%3A%2F%2Fshop.example%2Flp');
    assertApi('sendPixel').wasCalled();
- name: Conversion with an expired stored click removes it and does not send
  code: |-
    let removedKey, sent = false;
    const now = 1700000000000;
    const ttl = 1000*60*60*24*30;
    const mockData = { tagType: 'conversion', value: '10', orderId: 'x', factor: '1' };
    mock('getUrl', () => 'https://shop.example/thank-you');
    mock('getTimestampMillis', () => now);
    mockObject('localStorage', {
      getItem: () => (now - ttl - 1) + ' https://shop.example/lp',
      setItem: () => {},
      removeItem: (k) => { removedKey = k; }
    });
    mock('sendPixel', () => { sent = true; });
    runCode(mockData);
    assertThat(removedKey).isEqualTo('soluteclid');
    assertThat(sent).isEqualTo(false);
    assertApi('sendPixel').wasNotCalled();
    assertApi('gtmOnSuccess').wasCalled();
- name: Conversion without a stored click just succeeds
  code: |-
    let sent = false;
    const mockData = { tagType: 'conversion', value: '10', orderId: 'x', factor: '1' };
    mock('getUrl', () => 'https://shop.example/thank-you');
    mockObject('localStorage', {
      getItem: () => null,
      setItem: () => {},
      removeItem: () => {}
    });
    mock('sendPixel', () => { sent = true; });
    runCode(mockData);
    assertThat(sent).isEqualTo(false);
    assertApi('sendPixel').wasNotCalled();
    assertApi('gtmOnSuccess').wasCalled();
- name: Conversion with an undefined Order ID sends an empty oid
  code: |-
    let capturedUrl;
    const now = 1700000000000;
    const mockData = { tagType: 'conversion', value: '10', factor: '1' };
    mock('getUrl', () => 'https://shop.example/thank-you');
    mock('getTimestampMillis', () => now);
    mockObject('localStorage', {
      getItem: () => (now - 1000) + ' https://shop.example/lp',
      setItem: () => {},
      removeItem: () => {}
    });
    mock('sendPixel', (url, onSuccess) => { capturedUrl = url; onSuccess(); });
    runCode(mockData);
    assertThat(capturedUrl).isEqualTo('https://cmodul.solutenetwork.com/conversion?val=10&oid=&factor=1&url=https%3A%2F%2Fshop.example%2Flp');
    assertApi('sendPixel').wasCalled();
- name: Conversion with a malformed stored click (no URL part) removes it and does not send
  code: |-
    let removedKey, sent = false;
    const now = 1700000000000;
    const mockData = { tagType: 'conversion', value: '10', orderId: 'x', factor: '1' };
    mock('getUrl', () => 'https://shop.example/thank-you');
    mock('getTimestampMillis', () => now);
    mockObject('localStorage', {
      getItem: () => '' + (now - 1000),
      setItem: () => {},
      removeItem: (k) => { removedKey = k; }
    });
    mock('sendPixel', () => { sent = true; });
    runCode(mockData);
    assertThat(removedKey).isEqualTo('soluteclid');
    assertThat(sent).isEqualTo(false);
    assertApi('sendPixel').wasNotCalled();
    assertApi('gtmOnSuccess').wasCalled();


___NOTES___

Created on 10.9.2024, 15:36:20


