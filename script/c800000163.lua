--The Sacred Stone of Rausten
Duel.LoadScript("poj-utility.lua")
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE);e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON|CATEGORY_REMOVE)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH);e:SetTarget(s.tg);e:SetOperation(s.op);c:RegisterEffect(e)
end
s.listed_series={0x816}
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return POJ.canfusion(e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.op(e,tp) POJ.fusion(e,tp) end
