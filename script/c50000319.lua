--Summon the Dragon of Dreams!
local s,id=GetID()
function s.initial_effect(c)
 local e1=Fusion.CreateSummonEff({handler=c,fusfilter=s.fusfilter,matfilter=Fusion.OnFieldMat(Card.IsAbleToRemove),extrafil=s.extrafil,extraop=Fusion.BanishMaterial,extratg=s.extratg})
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_TRAP_ACT_IN_HAND)
 e2:SetCondition(s.handcon)
 c:RegisterEffect(e2)
end
s.listed_names={50000312}
function s.fusfilter(c)
 return c:IsRace(RACE_FIEND) or c:IsType(TYPE_PENDULUM)
end
function s.extrafil(e,tp,mg)
 if not Duel.IsPlayerAffectedByEffect(tp,CARD_SPIRIT_ELIMINATION) then
  return Duel.GetMatchingGroup(Fusion.IsMonsterFilter(Card.IsAbleToRemove),tp,LOCATION_GRAVE,0,nil)
 end
 return nil
end
function s.extratg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_MZONE|LOCATION_GRAVE)
end
function s.handcon(e)
 local tp=e:GetHandlerPlayer()
 return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0
  and Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,50000312),tp,LOCATION_ONFIELD,0,1,nil)
end
