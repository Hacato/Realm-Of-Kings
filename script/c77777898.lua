local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 local function f(tc) return W.rankspell(tc) and tc:IsAbleToHand() end
 local e=W.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc) if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and f(chkc) end;if chk==0 then return Duel.IsExistingTarget(aux.NecroValleyFilter(f),tp,LOCATION_GRAVE,0,1,nil) end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);Duel.SelectTarget(tp,aux.NecroValleyFilter(f),tp,LOCATION_GRAVE,0,1,2,nil) end,function(e,tp) local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e);if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end end,nil,nil,CATEGORY_TOHAND,EFFECT_FLAG_CARD_TARGET)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH);W.gyrepl(c)
 W.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS,EVENT_TO_GRAVE,nil,nil,nil,nil,function(e) c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1) end)
end
