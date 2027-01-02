--HN Alsgard
local s,id=GetID()
function s.initial_effect(c)
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_ACTIVATE)
 a:SetCode(EVENT_FREE_CHAIN)
 a:SetCategory(CATEGORY_TOGRAVE+CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_DRAW)
 a:SetOperation(s.activate)
 c:RegisterEffect(a)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetCode(EFFECT_EXTRA_MATERIAL)
 e:SetRange(LOCATION_FZONE)
 e:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e:SetTargetRange(1,0)
 e:SetOperation(function(c,e,tp,sg,mg,lc,og,chk) return #(sg&og)<=1 end)
 e:SetValue(s.extraval)
 c:RegisterEffect(e)
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_FIELD)
 p:SetCode(EFFECT_CANNOT_DISABLE_SUMMON)
 p:SetProperty(EFFECT_FLAG_IGNORE_RANGE+EFFECT_FLAG_SET_AVAILABLE)
 p:SetRange(LOCATION_FZONE)
 p:SetTargetRange(LOCATION_MZONE,0)
 p:SetTarget(function(e,c) return c:IsSetCard(0x4998) end)
 c:RegisterEffect(p)
 local p2=p:Clone()
 p2:SetCode(EFFECT_CANNOT_DISABLE_SPSUMMON)
 p2:SetTarget(function(e,c) return c:IsSetCard(0x998) and c:IsType(TYPE_LINK) and c:IsSummonType(SUMMON_TYPE_LINK) end)
 c:RegisterEffect(p2)
 local q=Effect.CreateEffect(c)
 q:SetDescription(aux.Stringid(id,0))
 q:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
 q:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 q:SetCode(EVENT_SUMMON_SUCCESS)
 q:SetProperty(EFFECT_FLAG_DELAY)
 q:SetRange(LOCATION_FZONE)
 q:SetCondition(function(e,tp,eg) return eg:IsExists(s.isbeta,1,nil,tp) end)
 q:SetTarget(s.thtg)
 q:SetOperation(s.thop)
 c:RegisterEffect(q)
 local d=Effect.CreateEffect(c)
 d:SetDescription(aux.Stringid(id,1))
 d:SetCategory(CATEGORY_REMOVE+CATEGORY_TODECK)
 d:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 d:SetCode(EVENT_DESTROYED)
 d:SetProperty(EFFECT_FLAG_DELAY)
 d:SetTarget(s.dtg)
 d:SetOperation(s.dop)
 c:RegisterEffect(d)
end
function s.cpu(c) return c:IsMonster() and c:IsOriginalSetCard(0x1998) end
function s.beta(c) return c:IsOriginalSetCard(0x4998) and c:IsMonster() and c:IsAbleToHand() end
function s.activate(e,tp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 local g=Duel.GetMatchingGroup(s.cpu,tp,LOCATION_HAND+LOCATION_MZONE,0,nil)
 if #g==0 then return end
 Duel.SendtoGrave(g,REASON_EFFECT)
 local ct=g:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)
 if ct==0 then return end
 local g2=Duel.GetMatchingGroup(s.beta,tp,LOCATION_DECK,0,nil)
 local n=math.min(ct,#g2)
 if n>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local sg=g2:Select(tp,n,n,nil)
  Duel.SendtoHand(sg,nil,REASON_EFFECT)
  Duel.ConfirmCards(1-tp,sg)
 end
 if ct>n then Duel.Draw(tp,ct-n,REASON_EFFECT) end
end
function s.extraval(chk,st,e,...)
 if chk~=0 then return end
 local tp,sc=...
 if st~=SUMMON_TYPE_LINK or not sc:IsSetCard(0x998) then return Group.CreateGroup() end
 local g=Duel.GetMatchingGroup(function(c) return c:IsFaceup() and c:IsSetCard(0x998) and c:IsType(TYPE_XYZ) end,tp,LOCATION_MZONE,0,nil)
 return Duel.GetOverlayGroup(tp,1,0,g):Filter(function(c) return c:IsSetCard(0x1998) or c:IsOriginalSetCard(0x4998) end,nil)
end
function s.isbeta(c,tp) return c:IsFaceup() and c:IsControler(tp) and c:IsSetCard(0x4998) end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local tc=eg:Filter(s.isbeta,nil,tp):GetFirst()
 if chk==0 then return tc and Duel.IsExistingMatchingCard(function(c) return s.beta(c) and c:GetOriginalCode()~=tc:GetOriginalCode() end,tp,LOCATION_DECK,0,1,nil) end
 e:SetLabel(tc:GetOriginalCode())
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,function(c) return s.beta(c) and c:GetOriginalCode()~=e:GetLabel() end,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
end
function s.lnk(c) return c:IsSetCard(0x998) and c:IsType(TYPE_LINK) end
function s.dtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.lnk,tp,LOCATION_GRAVE,0,nil)
 if chk==0 then return #g>0 end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,#g,tp,LOCATION_GRAVE)
end
function s.dop(e,tp)
 local g=Duel.GetMatchingGroup(s.lnk,tp,LOCATION_GRAVE,0,nil)
 if #g==0 then return end
 Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
 local n=g:FilterCount(Card.IsLocation,nil,LOCATION_REMOVED)
 if n==0 then return end
 local dg=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,nil)
 if #dg>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
  local sg=dg:Select(tp,1,math.min(n,#dg),nil)
  Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 end
end
