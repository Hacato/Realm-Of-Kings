local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.rankspellproc(c,id,2,false,true,true,function(e,tp,tc)
 local es=Effect.CreateEffect(c);es:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS);es:SetCode(EVENT_PHASE|PHASE_END);es:SetCountLimit(1);es:SetLabelObject(tc);es:SetLabel(tc:GetFieldID());es:SetReset(RESET_PHASE|PHASE_END);es:SetOperation(function(e,tp) local x=e:GetLabelObject();if x:IsFaceup() and x:IsLocation(LOCATION_MZONE) and x:GetFieldID()==e:GetLabel() then if not x:CheckRemoveOverlayCard(tp,1,REASON_EFFECT) or not x:RemoveOverlayCard(tp,1,1,REASON_EFFECT) then Duel.Destroy(x,REASON_EFFECT) end end end);Duel.RegisterEffect(es,tp)
 end)
end
