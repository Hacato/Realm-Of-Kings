--Baldr the Mega Monarch
local s,id=GetID()
function s.initial_effect(c)
 local procedure=aux.AddNormalSummonProcedure(c,true,true,1,1,SUMMON_TYPE_TRIBUTE,aux.Stringid(id,0),s.monstertribute)
 -- The core's extra-tribute list includes Spell/Traps even when a filtered
 -- one-tribute procedure supplies a monster-only group. Enforce that group here.
 procedure:SetCondition(s.onecon)
 procedure:SetTarget(s.onetg)
 local setproc=aux.AddNormalSetProcedure(c,true,true,1,1,SUMMON_TYPE_TRIBUTE,aux.Stringid(id,0),s.monstertribute)
 setproc:SetCondition(s.onecon)
 setproc:SetTarget(s.onetg)
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_SINGLE)
 e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e0:SetCode(EFFECT_ADD_EXTRA_TRIBUTE)
 e0:SetTargetRange(LOCATION_SZONE,0)
 e0:SetTarget(function(e,c) return c:IsSetCard(SET_MONARCH) and c:IsType(TYPE_SPELL|TYPE_TRAP) end)
 e0:SetValue(POS_FACEUP)
 c:RegisterEffect(e0)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,1))
 e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_RECOVER)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e1:SetCode(EVENT_SUMMON_SUCCESS)
 e1:SetCondition(function(e) return e:GetHandler():IsTributeSummoned() end)
 e1:SetTarget(s.thtg)
 e1:SetOperation(s.thop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_MATERIAL_CHECK)
 e2:SetValue(s.valcheck)
 e2:SetLabelObject(e1)
 c:RegisterEffect(e2)
end
s.listed_series={SET_MONARCH}
function s.monstertribute(c)
 return c:IsMonster() and c:IsLocation(LOCATION_MZONE) and c:IsTributeSummoned()
end
function s.validtribute(tc,c,tp,zone,relzone)
 return s.monstertribute(tc) and aux.IsZone(tc,relzone,tp)
  and Duel.GetMZoneCount(tp,tc,tp,LOCATION_REASON_TOFIELD,zone)>0
  and Duel.CheckTribute(c,1,1,Group.FromCards(tc),tp,zone)
end
function s.onecon(e,c,minc,zone,relzone,exeff)
 if not c then return true end
 if minc>1 then return false end
 local tp=c:GetControler()
 return Duel.GetTributeGroup(c):IsExists(s.validtribute,1,nil,c,tp,zone,relzone)
end
function s.onetg(e,tp,eg,ep,ev,re,r,rp,chk,c,minc,zone,relzone,exeff)
 local g=Duel.GetTributeGroup(c):Filter(s.validtribute,nil,c,tp,zone,relzone)
 if #g==0 then return false end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
 local sg=g:Select(tp,1,1,nil)
 if #sg~=1 then return false end
 sg:KeepAlive()
 e:SetLabelObject(sg)
 return true
end
function s.valcheck(e,c)
 local g=c:GetMaterial()
 e:GetLabelObject():SetLabel(g:IsExists(s.matfilter,1,nil) and 1 or 0)
end
function s.matfilter(c)
 return c:IsAttribute(ATTRIBUTE_LIGHT) or (c:IsLocation(LOCATION_SZONE) and c:IsFaceup() and c:IsType(TYPE_SPELL|TYPE_TRAP))
end
function s.thfilter(c,atk)
 return c:IsMonster() and c:IsAttack(atk) and c:IsDefense(1000) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,800)
  and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,2400) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_DECK)
 if e:GetLabel()==1 then Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,1600) end
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
 if not Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,800)
  or not Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,2400) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g1=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,800)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g2=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,2400)
 g1:Merge(g2)
 if #g1==2 then
  local ct=Duel.SendtoHand(g1,nil,REASON_EFFECT)
  if ct>0 then Duel.ConfirmCards(1-tp,g1:Filter(Card.IsLocation,nil,LOCATION_HAND)) end
  if ct==2 and e:GetLabel()==1 then
   Duel.Recover(tp,1600,REASON_EFFECT)
   local e1=Effect.CreateEffect(e:GetHandler())
   e1:SetType(EFFECT_TYPE_FIELD)
   e1:SetCode(EFFECT_SET_SUMMON_COUNT_LIMIT)
   e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
   e1:SetTargetRange(1,0)
   e1:SetValue(2)
   e1:SetReset(RESET_PHASE|PHASE_END)
   Duel.RegisterEffect(e1,tp)
  end
 end
end
