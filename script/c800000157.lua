--The Sacred Stone of Renais
Duel.LoadScript("poj-utility.lua")
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE);e:SetCode(EVENT_FREE_CHAIN);e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_RELEASE|CATEGORY_REMOVE)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH);e:SetTarget(s.tg);e:SetOperation(s.op);c:RegisterEffect(e)
end
s.listed_names={800000154}
s.listed_series={0x816}
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return POJ.canrit(e,tp,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
function s.op(e,tp) POJ.ritual(e,tp,false) end
